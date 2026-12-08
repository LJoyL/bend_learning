# Capstone: Breakout

The finish line of the curriculum. Each milestone must run before the
next starts. Design rule learned in the lessons: the game is **pure
folds and datatypes first**, IO/window last.

## State model (sketch — you refine it)

```
type Game is Data:
  Play{ball: Ball, paddle: Paddle, bricks: Array<U32>, score: U32, lives: U32}
  Won{score: U32}
  Lost{score: U32}
```

- Bricks: `Array<U32>`, 0 = alive, 1 = destroyed (an int array because
  that's what the in-place sugar serves).
- `step : Game -> Input -> Game` — the whole game logic, pure. Bounce,
  paddle move, brick hit, win/lose transitions.
- `view : Game -> Image` — pure render (`Pix`/`Qua` quadtrees).

## Milestones

- **M1 — pure core, terminal-testable.** Types + `step` + brick folds
  (`alive_count`, `any_alive`). Tests are plain defs printing values.
  No IO at all. (Lessons 1-4.)
- **M2 — alive.** `App.run` window, pointer `Event` moves the paddle,
  ball bounces at frame rate. (`tick` returns `Maybe` — `None` quits.)
  (Lesson 6.)
- **M3 — meaningful.** Score from a fold over bricks, win when all
  destroyed, lose on lives = 0 — transitions produce `Won`/`Lost`,
  never a "game over" flag. Rendering shows score/lives. (Lesson 4/5.)
- **M4 — proven.** `game/LAWS.bend` + `game/PROOF.bend`, gate:
  `bend PROOF.bend --verdict` prints `ALL PROOFS CHECK`. Candidate
  laws (pick ~3):
  1. score never decreases:  `score(step(g, i)) >= score(g)`
  2. destroyed stays destroyed: hit brick `i` twice, still destroyed
  3. ball stays in the arena: after `step`, position within bounds
  4. `Won` is unreachable in 0 steps from `start` (the "you can't win
     instantly" law from the official demo video)
  (Lesson 7.)
- **M5 — flex (optional).** Parallel score/brick fold via `a b = f(x) g(y)`
  and `!`; `Audio` on brick hits; then try the wrap-edges easter egg and
  watch M4's prover REFUSE it — the whole thesis of the language in one
  evening.

## Reference

- Official complete example to read at M2: `demos/app_pong_game_2d` in
  the bend repo (that's the "graduate" reading test).
- `bend guide` sections: Apps, IO; `bend base` for `Array`/`Maybe`.
