# Learning Bend 2

Bend 2 is **not** the old Bend 1 (the HVM2 GPU language) — programs do not carry
over. It's a Python-shaped, Haskell/Lean-flavored language with:

- **Dependent types + proofs** — `law` states a fact, `def` proves it. The
  compiler refuses to accept code that breaks a law (`LAWS.bend` / `PROOF.bend`).
- **Affine linearity** — values are used at most once; no GC, fast CPU/GPU code.
- **Divide-and-conquer parallelism** — `a b = f(x) g(y)` runs both at once;
  `f!(x)` sends the whole call tree to the GPU.

Full official guide: [`docs/GUIDE.md`](docs/GUIDE.md) — or run `bend guide`.
Base library reference: `bend base` (`bend base List` for one name).
Exercise file conventions (for whoever writes lessons): `exercises/TEMPLATE.md`.

## Environment

Bend 2 does not run natively on Windows; it's installed in **WSL (Ubuntu)** at
`~/.bend/bin/bend` (PATH already added to `~/.bashrc`).

Run a file from PowerShell:

    wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && ~/.bend/bin/bend <file>.bend"

In VS Code: install the recommended extensions (`.vscode/extensions.json`
will prompt) — **Bend 2** (`kbrianps.bend2`: highlighting, live
diagnostics, hover, formatting) and **Remote - WSL** (open the repo inside
Ubuntu and `bend` runs on PATH directly). `Ctrl+Shift+B` runs the current
`.bend` file in WSL via the repo's task. Settings keep files LF (required:
the toolchain lives on the Linux side).

For native binaries you also need clang 14+ in WSL (`sudo apt install clang`).
Without it, `bend file.bend` still checks and runs your code.

## Learning path

Work through one lesson at a time, one file per lesson: uncomment each
task skeleton, fill the `???`, re-run, then uncomment the test prints
to check against the expected values. Your code stays **local** — the
repo carries the pristine lessons, committed once before you start.
Each lesson reuses what came before.

1. **Syntax & pure functions** — `exercises/l1_basics.bend`
   Typed defs, `match`, operators need `(... : T)` annotation, no if-then-else
   (match on `True{}`/`False{}` instead), recursion with a shrinking first arg.

2. **Datatypes & pattern matching** — `exercises/l2_types.bend`
   `type X is Data:` (copyable) vs `is Type:`, constructor fields, nesting
   patterns.

3. **Linearity / quantities** — `exercises/l3_quantities.bend`
   The core mental model: `-x` erased, plain `x` affine (use ≤ 1×), `+x`
   reusable (needs `Data`). Closures are affine. This is the biggest habit
   change coming from other languages.

4. **Arrays & the Base library** — `exercises/l4_data.bend`
   `Array<T>` as a foldable quadtree (`ALeaf`/`ANode`), in-place
   `a[i] <- v`, read-pairs `Array<T> & T`, `List` (`Nil`/`Con`),
   `Maybe`/`Result`, the `T.verb` naming scheme, `bend base`.

5. **IO & monads** — `exercises/l5_io.bend` (written after L3/L4 clear)
   Owning `do` blocks: annotated `<-` binds, `Result`/`Maybe` monad
   blocks, `IO.time`/`IO.args`; task: text-mode bouncing-ball sim.

6. **The App layer** — `exercises/l6_app.bend` (written after L5)
   `Image` quadtrees (`Pix`/`Qua`), `Event` → `tick`, `App.run`;
   task: paddle follows the pointer.

7. **Laws & proofs** — `exercises/l7_laws.bend` (written after L6)
   `law` + matching `def`, induction with `%e : P` rewrites, `{==}`,
   `?TODO`; `bend PROOF.bend --verdict` as the gate.

## Capstone: Breakout (`game/`)

See `game/README.md` for the staged milestones: pure core (M1) → window
+ input (M2) → score/win/lose (M3) → proven laws in `LAWS.bend`/
`PROOF.bend` (M4) → optional parallel `!` polish (M5). The curriculum
exists to make M1–M4 buildable; parallelism is learned inside M5,
not as its own lesson.

## Running things

    bend file.bend            # type-check + run main
    bend file.bend -o file.js # emit JS (fast dev loop, single core)
    bend file.bend -o file    # native binary (needs clang; 19+ for `!`)
    bend guide                # print the official guide
    bend base                 # print the base library

## Known gotchas (read these early!)

- Nothing is inferred — annotate everything, e.g. `(a + b : U32)`, `{x : T}`.
- Numbers are `Nat`, `U32`, `F32` only. No U64/I64/F64.
- `match` only works on parameters/pattern-bound vars, never computed values —
  pipe the value into a helper def that matches on its parameter.
- Defs are checked in **file order**: you can only call defs defined above
  you, so mutual recursion is impossible — order them, or self-recurse.
- Destructuring (`P{a, b} = v`) is a `match`: it must cover every case,
  scrutinize a parameter, and be the first statement of its branch.
- A `Data` type can't hold `Array`/`List` fields (both are `Type`-quantity) —
  copyable state must be all-scalar. Constructor names are global (`Lost`
  belongs to `Event`!). `U32.shln/shrn` shift by a `Nat` (`1n`), not a U32.
- Recursive calls: the shrinking argument must come **first**.
- No `if`; branch via `match b: case True{}: ... case False{}: ...`.
- Parallel calls must be roughly equal in cost (fork-join scheduler).
- Strings are linked lists of chars — text processing is slow.
