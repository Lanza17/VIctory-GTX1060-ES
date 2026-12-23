# Security, Integrity & Clean-Room Policy (`VIctory-GTX1060-ES`)

This repository (`VIctory-GTX1060-ES`, licensed under **GPL-3.0-or-later**) follows strict **R2R clean-room, reproducibility, and operator-safety standards** across all Pascal (GTX 1060 6 GB) and Turing (GTX 1650 SUPER 4 GB) patches, launchers, profiles, and automation scripts.

---

## 1. Open-Source Text-Only Repository Policy

- **Source & patches only:** This repository distributes only open-source source code, unified `.patch` diffs, Rust modules (`pace.rs`), plain-text launcher scripts (`.cmd`, `.ps1`), configuration templates (`.ini.txt`, `.txt`, `.toml`), Python analysis/unit-test scripts, and Markdown documentation.
- **Zero proprietary binaries or game assets:** No executable (`.exe`, `.dll`, `.pdb`, `.sys`), console package (`.xvd`, `.xvc`, `.msixvc`), archive (`.rpf`, `.pak`, `.zip`, `.7z`), texture, audio, video, compiled shader (`.dxil`, `.dxbc`, `.cso`, `.spv`), or extracted game data may ever be committed. Users supply their own legally obtained game backup outside the repository.
- **Automated enforcement:**
  - `.gitignore` blocks binaries, dumps, logs, and local configuration files.
  - `cargo xtask policy` (and `.githooks/pre-commit`) enforces the file allowlist and content policy detailed in [docs/asset-policy.md](docs/asset-policy.md).
  - External BCPack decoder tables remain outside the source tree and are verified by SHA-256 digest as documented in [docs/asset-policy.md](docs/asset-policy.md).

---

## 2. Zero Secrets, Keys, PII, or Machine-Local Leaks

Every commit and release candidate must pass a leak audit verifying:

1. **Zero secrets or credentials:** No API keys, OAuth tokens, private keys, certificates, or `.env` secrets.
2. **Zero PII or local machine paths:** No personal usernames, machine hostnames, local drive paths to user profiles or game dumps, or private save identifiers inside tracked source, docs, patches, or launchers. Always use portable environment variables (e.g., `%LOCALAPPDATA%`, `%~dp0`, `$PSScriptRoot`) or generic placeholders (`<GAME_DATA_DIR>`, `<REPO_ROOT>`).
3. **Zero Python bytecode artifacts:** Always invoke Python tests and tools with `python -B` (or `PYTHONDONTWRITEBYTECODE=1`) so zero `__pycache__/` directories or `.pyc` files ever enter the working tree.
4. **Zero runtime logs or screenshots with user data:** Benchmark logs (`*.log`), crash dumps, and local swarm scratch outputs must remain excluded from commits and releases.

---

## 3. Offline / Single-Player & Anti-Cheat Gate

- **Strictly offline & single-player:** All compatibility layers, D3D12 translation patches, `meshemu` integrations, and shader/lighting profiles in this repository are strictly intended for **local, offline, single-player** technical preservation, research, and hardware optimization on user-owned backups.
- **No anti-cheat or DRM circumvention:** This project does **not** include, accept, or support multiplayer cheats, online service tampering, anti-cheat bypasses, DRM defeat mechanisms, or unauthorized network hooking.
- **No telemetry or hidden network calls:** Launchers and patches make zero background network connections. Optional package installation (`scripts/Bootstrap-SwarmAgents.ps1`) only executes explicit, auditable `winget`/`npm`/`ollama` commands when invoked by the user.

---

## 4. Safe PowerShell `-WhatIf`, Operator Consent & Rollback Policy

- **Mandatory dry-run support (`-WhatIf`):** All repository maintenance and automation scripts (`scripts/Rollback-Total.ps1`, `scripts/Bootstrap-SwarmAgents.ps1`) declare `[CmdletBinding(SupportsShouldProcess = $true)]` and must be verified with `-WhatIf` before execution:
  ```powershell
  pwsh -NoProfile -NonInteractive -File .\scripts\Rollback-Total.ps1 -WhatIf
  pwsh -NoProfile -NonInteractive -File .\scripts\Bootstrap-SwarmAgents.ps1 -WhatIf -IncludeProfilers
  ```
- **Non-destructive rollback guarantee:** `scripts/Rollback-Total.ps1` operates strictly inside the Git repository (cleaning temporary worktrees and restoring the target branch reference). It **never** deletes untracked local patches and **never** touches external user save data, game dumps, or unrelated directories.
- **Opt-in Administrator scripts:** Elevated helper scripts (`pascalvodka-aura/Fix-AntiCrash-TDR-10s-ADMIN.cmd`, `pascalvodka-aura/Fix-NVIDIA-ShaderHeap-ADMIN.cmd`) are plain-text, auditable, strictly opt-in, and modify only documented Windows/NVIDIA registry keys (`TdrDelay` / shader cache heap).
- **Operator-gated high-impact actions:** System-level firmware/UEFI/driver modifications (e.g., Resizable BAR / `NvStrapsReBar`, registry edits), modifying hash-verified portable packages (`Bin.sha256`), and remote `git push` operations require explicit human operator review and execution.

---

## 5. Artifact Verification (`SHA256SUMS`)

Release files (patches, `pace.rs`, launchers, INI profiles, operational scripts, and `RELEASE.nfo`) are indexed in [`SHA256SUMS`](SHA256SUMS). Before applying patches or running scripts from a release package, verify integrity with PowerShell or `sha256sum`:

```powershell
# PowerShell verification example
Get-Content .\SHA256SUMS | ForEach-Object {
    if ($_ -match '^([0-9a-fA-F]{64})\s+\*?(.+)$') {
        $expected = $Matches[1].ToLowerInvariant()
        $file     = $Matches[2].Trim()
        $actual   = (Get-FileHash -Algorithm SHA256 -Path $file).Hash.ToLowerInvariant()
        if ($actual -ne $expected) { throw "HASH MISMATCH: $file" }
    }
}
Write-Host "ALL SHA256SUMS VERIFIED OK"
```

---

## 6. Reporting Security, Licensing, or Policy Violations

If you discover a security bug, an unsafe script, a licensing conflict, or an accidental proprietary asset / PII leak:

1. **Do not redistribute** the affected artifact or commit.
2. Open a minimal report detailing the file path, commit hash, and reproduction steps (without pasting secrets or proprietary payloads).
3. If proprietary material or credentials ever enter Git history, follow [docs/asset-policy.md](docs/asset-policy.md) immediately: rewrite history with `git filter-repo --path <file> --invert-paths`, invalidate any exposed tokens, and rotate affected clones.
