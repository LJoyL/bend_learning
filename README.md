# bend_learning

Learning [Bend 2](https://bend-lang.com) — the new language with Python-shaped
syntax, dependent types + proofs, affine values, and CPU/GPU parallelism.
(Different language from the old GPU-Bend 1; programs don't carry over.)

- `LEARNING.md` — setup, learning path, gotchas
- `exercises/` — lessons: worked examples + tasks, compiler-verified green
- `game/` — capstone: Breakout, staged milestones ending in proven laws
- `docs/GUIDE.md` — vendored official guide (also printed by `bend guide`)

Bend 2 doesn't run natively on Windows — this repo is driven from WSL:

```powershell
wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && ~/.bend/bin/bend hello.bend"
```
