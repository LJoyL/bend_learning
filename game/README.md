# Capstone: Breakout

The finish line of the curriculum. Built and verified — what remains for
you is to *play* it (needs clang, see "Run it") and to extend M5.

## Files

| file | what | gate |
|---|---|---|
| `breakout.bend` | pure core (`step`), events (`tick`), quadtree render (`view`) | `bend breakout.bend` → ALL PROOFS CHECK (it just type-checks: no main) |
| `test.bend` | 11 behavior checks, M1–M3 | every printed line matches its comment |
| `LAWS.bend` | the spec, 5 laws (human-owned) | — |
| `PROOF.bend` | the proofs | `bend PROOF.bend` → ALL PROOFS CHECK |
| `main.bend` | the window (`App.run`) | see "Run it" |

## The state, and why it looks like this

```
type Game is Data:
  Play{bx, by, dx, dy, px, left, right, mask, score, lives}   # all U32/Bool
  Won{score: U32}
  Defeat{score: U32}
```

Two findings decided the shape (the compiler overruled the plan in
`game/README`'s first draft):

- **`Data` cannot hold `Array` or `List` fields** — both are `is Type:`/
  `Kind`, and a Data field must be Data. And `view: S -> S & Image` needs
  a *copyable* state (`+g2 = g`). So a game that wants proofs must be
  all-scalar — which is why the official pong demo is all scalars too.
- Hence **bricks = one `U32` bitmask**: bit `row*8+col` set = brick alive,
  all 32 alive = `4294967295`. Destroying = `and` with the complement bit.
  Win check = `mask == 0`. Score = +1 per cleared bit. All of it is plain
  arithmetic, so the laws below normalize to reflexivity.

Layout: 512×512, ball 8×8 at 3 px/frame, paddle 72×8 at y=480 moving
8 px/frame, 8×4 bricks of 64×16 in the band y∈[48,112), 3 lives.
`dx`/`dy` are `Bool` directions; `step` clamps positions before
subtracting so U32 never wraps.

## Laws (M4 — done)

`bend PROOF.bend` proves all five by computation (`{==}`):
`Won`/`Defeat` are absorbing for every score; one idle frame from the
start neither wins, breaks a brick, **nor costs a life** — that last one
caught a real bug (the first `step` decremented lives every frame, and
the `miss` test alone never would have shown it).

`--verdict` (the Lean kernel second-check) needs `lean` v4.34.0 —
install elan (`curl https://elan.lean-lang.org/elan-init.sh -sSfL | sh`,
toolchain `leanprover/lean4:v4.34.0`) to enable it.

## Run it (M2 — the one thing this box can't verify)

The app compiles and starts, then reports `Window.open: no display`:
bend wants a **native binary from a desktop session**. You need clang
(19+) in WSL, then:

    sudo apt install clang        # or clang-19 per the bend docs
    wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend/game && ~/.bend/bin/bend main.bend -o breakout && ./breakout"

If WSLg still says no display, `wsl --update` + `wsl --shutdown` from
PowerShell and retry (`echo $DISPLAY` should print `:0`).

## Language rules this project discovered

- defs are checked in file order: a def (or law proof) can only call
  *already-defined* defs; mutual recursion is impossible — pass the
  mutated pair as a parameter to the next def instead.
- destructuring `Play{...} = g` must be exhaustive, and is a `match`:
  only legal as a parameter (or pattern-chained) scrutinee, first thing
  in the branch, and a `Game`-typed one needs every case.
- match only scrutinizes parameters — computed Booleans get passed to a
  helper def that matches them (the `Pong.pick` idiom, everywhere here).
- `U32.shln/shrn` take a `Nat` count (`1n`); `U32.to_nat` bridges.
- constructor names are global: `Lost` was taken by `Event`, renamed
  `Defeat`.

## M5 (optional, yours)

Parallel `bits`-style folds with `!`, `Audio` on brick hits, angled
paddle bounces (make `dx` depend on where the ball lands), and a
wrap-around-edges easter egg — then watch `bend PROOF.bend` **refuse**
`idle_costs_no_life` variants it violates. That refusal is the thesis.
