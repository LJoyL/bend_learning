# M1-M3 behavior checks for the Breakout core. Every line's expected value
# is in the comment; the file is green when they all match.
import Base
import ./breakout.bend as B

def score_of(g: B.Game) -> U32:
  match g:
    case B.Won{score}:
      score
    case B.Defeat{score}:
      score
    case B.Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      score

def lives_of(g: B.Game) -> U32:
  match g:
    case B.Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      lives
    case _:
      0

def y_of(g: B.Game) -> U32:
  match g:
    case B.Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      by
    case _:
      0

def px_of(g: B.Game) -> U32:
  match g:
    case B.Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      px
    case _:
      0

def bits(+d: Nat, +mask: U32, +acc: U32) -> U32:
  match d:
    case 0n:
      acc
    case 1n+k:
      bits(k, U32.shrn(mask, 1n), (acc + U32.and(mask, 1) : U32))

def alive(g: B.Game) -> U32:
  bits(32n, B.mask_of(g), 0)

def advance(+n: Nat, g: B.Game) -> B.Game:
  match n:
    case 0n:
      g
    case 1n+k:
      advance(k, B.step(g))

# aimed snapshot: ball center at (256,110) moving up, about to erase the
# brick at row 3 col 4 (index 28)
def aimed() -> B.Game:
  B.Play{252, 106, True{}, False{}, 220, False{}, False{}, 4294967295, 0, 3}

def last_alive() -> B.Game:
  B.Play{10, 52, True{}, False{}, 220, False{}, False{}, 1, 41, 3}

def falling(+lives: U32) -> B.Game:
  B.Play{250, 502, True{}, True{}, 100, False{}, False{}, 4294967295, 7, lives}

def holding(+left: Bool, +px: U32) -> B.Game:
  B.Play{252, 400, True{}, False{}, px, left, False{}, 4294967295, 0, 3}

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("init:            score=" ++ U32.show(score_of(B.init())) ++ " lives=" ++ U32.show(lives_of(B.init())) ++ " bricks=" ++ U32.show(alive(B.init())))            # 0 3 32
    IO.print("60 idle frames:  score=" ++ U32.show(score_of(advance(60n, B.init()))) ++ " bricks=" ++ U32.show(alive(advance(60n, B.init()))) ++ " y=" ++ U32.show(y_of(advance(60n, B.init()))))   # 0 32 220
    IO.print("brick hit:       score=" ++ U32.show(score_of(B.step(aimed()))) ++ " bricks=" ++ U32.show(alive(B.step(aimed()))))                                                    # 1 31
    IO.print("same brick:      score=" ++ U32.show(score_of(B.step(B.step(aimed())))) ++ " bricks=" ++ U32.show(alive(B.step(B.step(aimed())))))                                    # 1 31 (dead stays dead)
    IO.print("last brick:      won=" ++ Bool.show(B.is_won(B.step(last_alive()))) ++ " score=" ++ U32.show(score_of(B.step(last_alive()))))                                          # True 42
    IO.print("miss:            lives=" ++ U32.show(lives_of(B.step(falling(3)))) ++ " y=" ++ U32.show(y_of(B.step(falling(3)))))                                                    # 2 400
    IO.print("last miss:       score=" ++ U32.show(score_of(B.step(falling(1)))))                                                                                                    # 7 (Defeat)
    IO.print("200 frames safe: y=" ++ U32.show(y_of(advance(200n, falling(3)))) ++ " lives=" ++ U32.show(lives_of(advance(200n, falling(3)))))                                         # 0 0 (long since Defeat)
    IO.print("absorbing:       " ++ Bool.show(B.is_won(B.step(B.Won{7}))) ++ " " ++ U32.show(score_of(B.step(B.Won{7}))) ++ " " ++ U32.show(score_of(B.step(B.Defeat{9}))))         # True 7 9
    IO.print("paddle left:     px=" ++ U32.show(px_of(B.step(holding(True{}, 220)))))                                                                                                # 212
    IO.print("paddle clamp:    px=" ++ U32.show(px_of(B.step(holding(True{}, 2)))))                                                                                                 # 0
