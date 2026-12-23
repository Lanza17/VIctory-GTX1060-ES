# Swarm TODO — Propiedad Exclusiva de Archivos por Worktree

| ID | Rol / Agente | Worktree / Modo | Archivos Exclusivos | Estado |
| :--- | :--- | :--- | :--- | :--- |
| `SWM-00` | `SUPERVISOR` | Solo lectura | Relevamiento Fase 0 (OS, silicio, repos, CLIs) | `VERIFIED` |
| `SWM-01` | `SUPERVISOR` | `feat/r2r-swarm-turing-4gb` | `.mcp.json`, `.gitignore`, `swarm/*`, `.vscode/*`, `scripts/Bootstrap-SwarmAgents.ps1`, `scripts/Rollback-Total.ps1` | `VERIFIED` |
| `SWM-02` | `RE-SCOUT` (`codex` `gpt-6-astra`) | Fase 2 solo lectura | `swarm/bus/audit-codex-rescout.md` (gitignored) | `VERIFIED` |
| `SWM-03` | `CORE-BUILDER` (`ollama:qwen2.5-coder:3b`) | Fase 2 solo lectura | `swarm/bus/audit-ollama-corebuilder.md` (descartado por alucinaciones 3B) | `REVERTED` |
| `SWM-04` | `REDTEAM-AUDITOR` (`codex` `gpt-6-astra`) | Fase 2 solo lectura | `swarm/bus/audit-codex-redteam.md` (gitignored) | `VERIFIED` |
| `SWM-05` | `codex-bridge` (Cross-Talk) | Fase 2 solo lectura | `swarm/bus/consensus-table.md` (gitignored) + broadcast al Swarm Board | `VERIFIED` |
| `SWM-06` | `patch-verifier` | Worktree temporal `38f857fd` (eliminado) | `pascalvodka-aura/patches/11..14` (`14/14` PASS), `pascalvodka-aura/VANGUARD-3.md` | `VERIFIED` |
| `SWM-07` | `turing-architect` | `feat/r2r-swarm-turing-4gb` | `pascalvodka-aura/Jugar-GTX1650S-4GB-Turing.cmd`, `pascalvodka-aura/settings-turing-4gb.ini.txt`, `docs/TURING-4GB-VR-FIXES.md`, `pascalvodka-aura/README.md` | `VERIFIED` |
| `SWM-08` | `r2r-packager` + `SUPERVISOR` | `feat/r2r-swarm-turing-4gb` | `SECURITY.md`, `docs/CODEX-MASTER-PROMPT-TURING-4GB.md`, `RELEASE.nfo`, `CHANGELOG.md`, `SHA256SUMS`, commit local R2R | `VERIFIED` |
