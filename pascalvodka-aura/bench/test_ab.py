import tempfile
import unittest
from pathlib import Path
import ab


class Measurements(unittest.TestCase):
    def summarize(self, lines):
        with tempfile.TemporaryDirectory() as tmp:
            log = Path(tmp) / "run.log"
            log.write_text("".join(f"2026-01-01T00:00:0{i}.000000Z {line}\n" for i, line in enumerate(lines)),
                           encoding="utf8")
            return ab.analyze(log, 0, 20, timeline=True)

    def test_two_formats_record_one_frame(self):
        info = ("INFO hitch: 40.0 ms between presents: preparing 2.0 ms (title memory copies 0.1), "
                "waiting for the card 0.0, copying back 0.0, other 38.0; 6400 draws, 70 submissions")
        warn = "WARN hitch: frame interval exceeded threshold dt_ms=40.0 prep_ms=2.0 draws=6400"
        r = self.summarize([info, warn, info, warn])
        self.assertEqual(r["frame_ms"]["n"], 2)
        self.assertEqual(r["sampled_base_fps"], 25)
        self.assertEqual(r["other_ms"]["avg"], 38)
        self.assertEqual(r["draws_ge_5500"], 2)
        self.assertIsNone(r["pressure_refused_max"])

    def test_memory_and_indirect_drops_are_different(self):
        r = self.summarize(["INFO card memory summary pools=Streamed 522, Copies 641, Geometry 696 "
                            "card_mb=4900 budget_mb=4850 target_mb=4690 dropped=4 no_room=678 refused=0",
                            "INFO 25.0 fps, 40.0 ms/frame (4.0 ms preparing), 5280 draws/frame; dropped per frame: "
                            "0 without a host pipeline (0 being made), 8 indirect executions"])
        self.assertEqual(r["card_samples"][0]["dropped"], 4)
        self.assertEqual(r["card_samples"][0]["Streamed_mb"], 522)
        self.assertEqual(r["max_sampled_dropped_draws_per_frame"], 0)
        self.assertEqual(r["max_sampled_dropped_indirect_per_frame"], 8)
        self.assertNotIn("sampled_base_fps", r)

    def test_pacing_and_load(self):
        r = self.summarize([f"WARN hitch: frame interval exceeded threshold dt_ms={x} draws=1"
                            for x in (20, 20, 28, 10)])
        self.assertEqual(r["largest_delta_ms"], 18)
        self.assertEqual(r["frame_ms"]["p99"], 28)
        self.assertIsNone(r["first_500_draws_s"])
        self.assertTrue(r["notes"])


    def test_foliage_pairs_cover_both_mesh_labels(self):
        sample = {
            "draws: mesh adc5c689b0552cc2 + pixel 64ea0f3428db6a24": 10,
            "draws: [mesh 89a622617919c92a] + [pixel 6539386abadf88c7]": 5,
            "draws: mesh 0000000000000000 + pixel 6539386abadf88c7": 2,
            "draws: vertex 0000000000000000 + pixel 64ea0f3428db6a24": 42,
            "between lists: after draws: mesh adc5c689b0552cc2 + pixel 64ea0f3428db6a24": 65,
        }
        self.assertEqual(ab.mesh_times(sample, 10), dict(mesh_ms=1.7, foliage_ms=1.5,
                                                         foliage_rigid_ms=1, foliage_skinned_ms=.5))
        self.assertEqual(ab.mesh_times({}, 10), {})

if __name__ == "__main__":
    unittest.main()
