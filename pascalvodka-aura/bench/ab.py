"""Compara registros stderr de PascalVODKA. Requiere LARP_HITCH_MS=1 y LARP_LOG=info.

python ab.py A.log B.log --start 80 --end 120 --timeline
Los tiempos se alinean al inicio del proceso por process_age_s cuando está disponible.
Usa los intervalos de presents del título, excluye cuadros generados y no suma
los contadores de trabajo anidados. Las muestras de memoria son discontinuas.
"""
import argparse
import datetime as dt
import json
import math
import re
import statistics as st
from collections import Counter
from pathlib import Path


ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")
DATE = re.compile(r"(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)(?:\.(\d+))?Z")
PAIR = re.compile(r'\b(\w+)="?(-?\d+(?:\.\d+)?)')
INFO = re.compile(
    r"hitch: ([\d.]+) ms between presents: preparing ([\d.]+) ms "
    r"\(title memory copies ([\d.]+)\), waiting for the card ([\d.]+), "
    r"copying back ([\d.]+), other ([\d.]+); (\d+) draws, (\d+) submissions"
)
INTERVAL = re.compile(
    r"times between presents over (\d+) frames: .*?99th ([\d.]+), longest ([\d.]+); "
    r".*?largest ([\d.]+); total interval (\d+) us"
)
SNAP = re.compile(r"([\d.]+) fps, ([\d.]+) ms/frame .*?(\d+) draws/frame; dropped per frame: (\d+)"
                  r"(?: without a host pipeline \(\d+ being made\), (\d+) indirect executions)?")
KINDS = re.compile(r"time by kind of work .*?ms a frame: (.*)")
QUEUE = re.compile(
    r"time by what ran .*?over (\d+) frames: graphics queue ([\d.]+) ms .*?"
    r"compute queue ([\d.]+) ms .*?, ([\d.]+) marks not taken .*?the longest stretch in ms\): "
    r"(.*?); the draws of all pipelines .*?as ms a frame: (.*)"
)
FATAL = re.compile(r"DXGI_ERROR_DEVICE_(?:HUNG|REMOVED|RESET)|0x887a000[567]|device removed|panicked at|fatal runtime error", re.I)

FOLIAGE = {
    ("adc5c689b0552cc2", "64ea0f3428db6a24"): "foliage_rigid_ms",
    ("89a622617919c92a", "6539386abadf88c7"): "foliage_skinned_ms",
}


def mesh_times(pipelines, n):
    """Use listed draw times once. Last stages and queue totals overlap them."""
    totals = Counter()
    for key, time in pipelines.items():
        if not key.startswith("draws: "):
            continue
        labels = dict(re.findall(r"\b(mesh|pixel) ([a-f0-9]{16})\b", key.lower()))
        if "mesh" not in labels:
            continue
        totals["mesh_ms"] += time
        if name := FOLIAGE.get((labels["mesh"], labels.get("pixel"))):
            totals[name] += time
            totals["foliage_ms"] += time
    return {k: round(v / n, 3) for k, v in totals.items()}


def fields(line):
    return {k: float(v) if "." in v else int(v) for k, v in PAIR.findall(line)}


def read_log(path):
    with path.open("rb") as f:
        head = f.read(100)
    codec = "utf-16" if head[:2] in (b"\xff\xfe", b"\xfe\xff") else "utf-16-le" if b"\x00" in head else "utf-8-sig"
    origin = first = None
    clock, seen = 0, []
    with path.open(encoding=codec, errors="replace") as f:
        for raw in f:
            line = ANSI.sub("", raw).strip()
            if m := DATE.search(line):
                stamp = dt.datetime.fromisoformat(m[1]).replace(tzinfo=dt.timezone.utc).timestamp()
                clock = stamp + float("0." + (m[2] or "0"))
                if first is None:
                    first = clock
            if "input script: played" in line and "process_age_s=" in line:
                origin = clock - fields(line)["process_age_s"]
            if first is not None and (any(x in line for x in (
                "hitch:", "card memory summary", "times between presents over", "LARP_CARD_TIMES",
                "draws/frame", "streaming pressure:", " ERROR ", "input script:"
            )) or FATAL.search(line)):
                seen.append((clock, line))
    if first is None:
        raise ValueError("No hay marcas de tiempo UTC en el registro.")
    zero = origin if origin is not None else first
    return ("process_age_s" if origin is not None else "first_log", round(clock - zero, 3),
            [(round(t - zero, 6), line) for t, line in seen])


def distribution(vals):
    if not vals:
        return {}
    v = sorted(vals)
    def at(f):
        return v[math.floor((len(v) - 1) * f + .5)]
    return dict(n=len(v), avg=round(st.fmean(v), 3), p50=at(.5), p95=at(.95), p99=at(.99), peak=v[-1])


def analyze(path, start, end, timeline=False):
    aligned, last, lines = read_log(path)
    info, warn, cards, periods, snapshots, refused = [], [], [], [], [], []
    failures = Counter()
    gpu_totals, top_stages, top_pipelines = Counter(), Counter(), Counter()
    kinds, gpu_frames = {}, 0
    ni, nw = 0, 0
    first_heavy = None
    for t, line in lines:
        inside = start <= t < end
        if m := FATAL.search(line):
            failures[m[0].lower()] += 1
        if m := INFO.search(line):
            ni += 1
            if first_heavy is None and int(m[7]) >= 500:
                first_heavy = round(t, 3)
            if inside:
                info.append(dict(zip(("dt_ms", "prep_ms", "copies_ms", "gpu_wait_ms", "copyback_ms", "other_ms",
                                      "draws", "submissions"), map(float, m.groups()))))
        elif "hitch: frame interval exceeded threshold" in line:
            d = fields(line)
            if "dt_ms" in d:
                nw += 1
                if first_heavy is None and d.get("draws", 0) >= 500:
                    first_heavy = round(t, 3)
                if inside:
                    warn.append(d)
        elif m := INTERVAL.search(line):
            n, p99, peak, delta, us = map(float, m.groups())
            if inside and t - us / 1e6 >= start:
                periods.append(dict(t=round(t, 3), frames=int(n), info=ni, warn=nw,
                                    fps=round(n * 1e6 / us, 3), p99=p99, peak=peak, delta=delta, us=int(us)))
            ni, nw = 0, 0
        elif inside and (m := SNAP.search(line)):
            snapshots.append(dict(t=round(t, 2), fps=float(m[1]), draws=int(m[3]), dropped_draws=int(m[4]),
                                  dropped_indirect=int(m[5]) if m[5] is not None else None))
        elif inside and "card memory summary" in line:
            d = fields(line)
            d.update({k + "_mb": int(v) for k, v in re.findall(r"\b(Copies|Geometry|Textures|Targets|Streamed) (\d+)", line)})
            cards.append(dict(t=round(t, 2), **d))
        elif inside and "streaming pressure:" in line:
            refused.append(fields(line).get("refused", 0))
        elif m := KINDS.search(line):
            kinds = {name.replace(" ", "_"): float(v) for name, v in re.findall(r"([^,]+?) ([\d.]+)(?:, |$)", m[1])}
        elif inside and (m := QUEUE.search(line)):
            n = int(m[1])
            if not periods or abs(t - periods[-1]["t"]) > 1:
                continue
            gpu_frames += n
            for k, value in dict(kinds, graphics_ms=m[2], compute_ms=m[3], missed_marks=m[4]).items():
                gpu_totals[k] += float(value) * n
            for key, val in re.findall(r"(?:^|; )(.+?) ([\d.]+) \([\d.]+, [\d.]+\)(?=; |$)", m[5]):
                top_pipelines[key] += float(val) * n
            for item in m[6].split("; "):
                if found := re.fullmatch(r"(.+) ([\d.]+)", item):
                    top_stages[found[1]] += float(found[2]) * n

    records = warn if len(warn) >= len(info) else info
    report = dict(file=str(Path(path.parent.name) / path.name), clock=aligned, last_s=last,
                  first_500_draws_s=first_heavy, info_n=len(info), warn_n=len(warn),
                  log_failure_matches=dict(failures), card_samples=cards, pressure_refused_max=max(refused, default=None))
    notes = []
    if start < (first_heavy if first_heavy is not None else math.inf):
        notes.append("La ventana puede incluir carga o menú. Revisar las capturas antes de comparar.")
    if not records:
        notes.append("Sin intervalos individuales. Revisar LARP_HITCH_MS=1 y LARP_LOG=info.")
    elif not any(r.get("draws", 0) >= 500 for r in records):
        notes.append("No hay cuadros con 500 o más draws. Verificar carga o menú.")
    if len(warn) != len(info):
        notes.append("INFO y WARN difieren en cobertura. Verificar n de cada métrica en --json.")
    if periods:
        n = sum(p["frames"] for p in periods)
        us = sum(p["us"] for p in periods)
        report["full_windows"] = dict(count=len(periods), n=n, base_fps=round(1e6 * n / us, 3),
                                      frame_ms=round(us / 1000 / n, 3), worst_p99_ms=max(p["p99"] for p in periods),
                                      max_within_window_delta_ms=max(p["delta"] for p in periods))
        if any(p["frames"] != max(p["info"], p["warn"]) for p in periods):
            notes.append("Hay intervalos sin desglose individual. Para FPS usar full_windows.")
    else:
        notes.append("Sin períodos completos de 5 s.")
    if records:
        durations = [r["dt_ms"] for r in records]
        ms = sum(durations)
        report["sampled_base_fps"] = round(len(durations) * 1000 / ms, 3) if ms else None
        report["sampled_seconds"] = round(ms / 1000, 3)
        report["frame_ms"] = distribution(durations)
        report["largest_delta_ms"] = round(max((abs(x - y) for x, y in zip(durations, durations[1:])), default=0), 1) if len(durations) > 1 else None
        report["draws_ge_5500"] = sum(r.get("draws", 0) >= 5500 for r in records)
        keys = "draws prep_ms gpu_wait_ms thin_wait_ms heapfeed_ms copies_ms copies_mb copyback_ms present_ms pso_wait_ms other_ms submissions"
        for key in keys.split():
            src = records if key in records[0] else info if info and key in info[0] else warn
            vals = [r[key] for r in src if key in r]
            if vals:
                report[key] = distribution(vals)
        if abs(min(last, end) - start - ms / 1000) > .3:
            notes.append("La suma de los intervalos difiere en más de 0,3 s de la ventana. Comprobar cobertura.")
    if end < math.inf and last + .1 < end:
        notes.append("El registro termina antes del fin solicitado.")
    if not cards:
        notes.append("Sin muestra de VRAM en la ventana.")
    if snapshots:
        report["max_sampled_dropped_draws_per_frame"] = max(s["dropped_draws"] for s in snapshots)
        report["max_sampled_dropped_indirect_per_frame"] = max(
            (s["dropped_indirect"] for s in snapshots if s["dropped_indirect"] is not None), default=None)
    if gpu_frames:
        def weighted(c):
            return {key: round(value / gpu_frames, 3) for key, value in c.most_common(12)}
        listed = mesh_times(top_pipelines, gpu_frames)
        if listed.get("mesh_ms", 0) > gpu_totals.get("mesh-shader_draws", 0) / gpu_frames + 0.1:
            notes.append("El total mesh por categoría es menor que los draws mesh listados. Revisar etiquetas.")
        report["gpu"] = dict(n=gpu_frames, means=weighted(gpu_totals), top_last_stage_ms_lower_bound=weighted(top_stages),
                             listed_ms_lower_bound=listed,
                             top_pipelines_ms_lower_bound=weighted(top_pipelines))
    if timeline:
        report.update(periods=periods, snapshots=snapshots)
    report["notes"] = notes
    return report


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("logs", type=Path, nargs="+")
    ap.add_argument("--start", default=0, type=float)
    ap.add_argument("--end", default=math.inf, type=float)
    ap.add_argument("--timeline", action="store_true")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()
    if args.start >= args.end:
        ap.error("--start debe ser menor que --end")
    reports = [analyze(f, args.start, args.end, args.timeline) for f in args.logs]
    if len(reports) == 2 and all(r.get("draws") for r in reports):
        a, b = (r["draws"]["avg"] for r in reports)
        if a <= 0 or abs(b-a) > .10 * a:
            reports[1]["notes"].append("Diferencia de carga superior al 10 % o referencia sin dibujos. No comparar FPS.")
    if args.json:
        print(json.dumps(reports, indent=2))
    else:
        for report in reports:
            for k, v in report.items():
                if isinstance(v, dict) and "avg" in v and not args.timeline:
                    print(k, v["avg"], "(p99", str(v["p99"]) + ", max", str(v["peak"]) + ")")
                elif isinstance(v, list):
                    for item in v:
                        print(k, item)
                else:
                    print(k, v)
            print()
