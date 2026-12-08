# Breakout — capstone. Pure core + render + App glue, no main (importable).
# Window: bend main.bend | checks: bend test.bend | laws: bend PROOF.bend
#
# Layout: 512x512, quadtree depth 9. Bricks: 8 cols x 4 rows of 64x16 px,
# band y in [48,112), index = row*8 + col. The 32 alive-bits live in ONE
# U32 mask: a `Data` type cannot hold Array or List fields (the compiler
# refuses), and `view` needs a copyable state — so all state is scalars.
import Base

# dx True = right, dy True = down. Ball 8x8, speed 3. Paddle 72x8 at y=480,
# speed 8, x in [0,440]. 3 lives.
type Game is Data:
  Play{bx: U32, by: U32, dx: Bool, dy: Bool, px: U32, left: Bool, right: Bool, mask: U32, score: U32, lives: U32}
  Won{score: U32}
  Defeat{score: U32}

def init() -> Game:
  Play{252, 400, True{}, False{}, 220, False{}, False{}, 4294967295, 0, 3}

def is_won(g: Game) -> Bool:
  match g:
    case Won{score}:
      True{}
    case _:
      False{}

def mask_of(g: Game) -> U32:
  match g:
    case Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      mask
    case _:
      0

def lives_of(g: Game) -> U32:
  match g:
    case Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      lives
    case _:
      0

# --- pure helpers -------------------------------------------------------

def move(+px: U32, left: Bool, right: Bool) -> U32:
  match left right:
    case True{} False{}:
      Bool.pick(U32, U32.is_le(px, 8), 0, (px - 8 : U32))
    case False{} True{}:
      Bool.pick(U32, U32.is_le(440, px), 440, (px + 8 : U32))
    case _ _:
      px

# kill the brick the ball center sits on; (new mask, hit)
def brick_result.go(alive: Bool, +mask: U32, +bit: U32) -> U32 & Bool:
  match alive:
    case True{}:
      (U32.and(mask, U32.not(bit)), True{})
    case False{}:
      (mask, False{})

def brick_result(+mask: U32, +bx: U32, +by: U32, in_band: Bool) -> U32 & Bool:
  +cy = (by + 4 : U32)
  +cx = (bx + 4 : U32)
  +idx = (((cy - 48 : U32) / 16 : U32) * 8 + ((cx : U32) / 64 : U32) : U32)
  +bit = U32.shln(1, U32.to_nat(idx))
  brick_result.go(Bool.and(in_band, U32.is_ne(U32.and(mask, bit), 0)), mask, bit)

# --- one frame ----------------------------------------------------------

def finish.brick(hit_b: Bool, done: Bool, empty: Bool, +lives: U32, +mask: U32,
    +score: U32, +bx: U32, +by: U32, dx: Bool, dy: Bool, +px: U32, left: Bool,
    right: Bool) -> Game:
  match hit_b:
    case True{}:
      match done:
        case True{}:
          Defeat{score}
        case False{}:
          Play{252, 400, True{}, False{}, px, left, right, mask, score,
            (lives - 1 : U32)}
    case False{}:
      match empty:
        case True{}:
          Won{score}
        case False{}:
          Play{bx, by, dx, dy, px, left, right, mask, score, lives}

def finish(hit_b: Bool, done: Bool, br: U32 & Bool, +lives: U32, +bx: U32, +by: U32,
    dx: Bool, dy: Bool, +px: U32, left: Bool, right: Bool, +score: U32) -> Game:
  (mask2, hit) = br
  +m2 = mask2
  finish.brick(hit_b, done, U32.is_eq(m2, 0), lives, m2,
    Bool.pick(U32, hit, (score + 1 : U32), score), bx, by, dx, dy, px, left, right)

def step(+g: Game) -> Game:
  match g:
    case Won{score}:
      Won{score}
    case Defeat{score}:
      Defeat{score}
    case Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      +px2 = move(px, left, right)
      +bx2 = Bool.pick(U32, dx, Bool.pick(U32, U32.is_le(501, bx), 504, (bx + 3 : U32)), Bool.pick(U32, U32.is_le(bx, 2), 0, (bx - 3 : U32)))
      +by2 = Bool.pick(U32, dy, Bool.pick(U32, U32.is_le(501, by), 504, (by + 3 : U32)), Bool.pick(U32, U32.is_le(by, 2), 0, (by - 3 : U32)))
      +hit_l = U32.is_le(bx2, 0)
      +hit_r = U32.is_le(504, bx2)
      +dx2 = Bool.pick(Bool, Bool.or(hit_l, hit_r), Bool.pick(Bool, hit_l, True{}, False{}), dx)
      +bx3 = Bool.pick(U32, Bool.or(hit_l, hit_r), bx, bx2)
      +hit_t = U32.is_le(by2, 0)
      +dy2 = Bool.pick(Bool, hit_t, True{}, dy)
      +by3 = Bool.pick(U32, hit_t, by, by2)
      +hit_b = U32.is_le(504, by3)
      +xov = Bool.and(U32.is_le(px2, (bx3 + 8 : U32)), U32.is_le(bx3, (px2 + 72 : U32)))
      +yov = Bool.and(U32.is_le(480, (by3 + 8 : U32)), U32.is_le(by3, 488))
      +pad = Bool.and(dy2, Bool.and(xov, yov))
      +by4 = Bool.pick(U32, pad, 472, by3)
      +dy3 = Bool.pick(Bool, pad, False{}, dy2)
      +in_band = Bool.and(U32.is_le(48, by4), U32.is_lt(by4, 112))
      finish(hit_b, U32.is_eq(lives, 1), brick_result(mask, bx3, by4, in_band),
        lives, bx3, by4, dx2, dy3, px2, left, right, score)

# --- events -------------------------------------------------------------

def set_key(on: Bool, down: Bool, old: Bool) -> Bool:
  match on:
    case True{}:
      down
    case False{}:
      old

def key_event(+code: U32, +down: Bool, +g: Game) -> Game:
  match g:
    case Won{score}:
      Won{score}
    case Defeat{score}:
      Defeat{score}
    case Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      Play{bx, by, dx, dy, px,
        set_key(U32.is_eq(code, 63234), down, left),
        set_key(U32.is_eq(code, 63235), down, right),
        mask, score, lives}

def event(e: Event, g: Game) -> Maybe<Game>:
  match e:
    case Key{27, True{}}:
      None{}
    case Key{code, down}:
      Some{key_event(code, down, g)}
    case Close{}:
      None{}
    case _:
      Some{g}

def apply_events(xs: List<Event>, g: Game) -> Maybe<Game>:
  match xs:
    case []:
      Some{g}
    case e <> rest:
      Maybe.bind(&1, Game, Game, event(e, g), g2 => apply_events(rest, g2))

def tick(events: List<Event>, g: Game) -> IO(Maybe<Game>):
  IO.pure(Maybe<Game>, Maybe.bind(&1, Game, Game, apply_events(events, g),
    g2 => Some{step(g2)}))

# --- render (quadtree, same scheme as the official pong demo) -----------

def inside(+x0: U32, +y0: U32, +s: U32, +rx: U32, +ry: U32, rw: U32, rh: U32) -> Bool:
  ((rx <= x0) && (x0 + s <= rx + rw) && (ry <= y0) && (y0 + s <= ry + rh) : U32)

def outside(+x0: U32, +y0: U32, +s: U32, +rx: U32, +ry: U32, rw: U32, rh: U32) -> Bool:
  ((x0 + s <= rx) || (rx + rw <= x0) || (y0 + s <= ry) || (ry + rh <= y0) : U32)

def row_color(+row: U32) -> U32:
  Bool.pick(U32, U32.is_eq(row, 0), 16711680,
    Bool.pick(U32, U32.is_eq(row, 1), 16753920,
      Bool.pick(U32, U32.is_eq(row, 2), 65280, 255)))

def brick_color(+x: U32, +y: U32, +mask: U32) -> U32:
  +in_band = Bool.and(U32.is_le(48, y), U32.is_lt(y, 112))
  +row = ((y - 48 : U32) / 16 : U32)
  +idx = (row * 8 + ((x : U32) / 64 : U32) : U32)
  +bit = U32.shln(1, U32.to_nat(idx))
  +lit = Bool.and(in_band, U32.is_ne(U32.and(mask, bit), 0))
  Bool.pick(U32, lit, row_color(row), 0)

def color(+x: U32, +y: U32, +g: Game) -> U32:
  match g:
    case Won{score}:
      0
    case Defeat{score}:
      0
    case Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      Bool.pick(U32, inside(x, y, 1, bx, by, 8, 8), 16763904,
        Bool.pick(U32, inside(x, y, 1, px, 480, 72, 8), 16777215,
          brick_color(x, y, mask)))

def single_cell(+s: U32, +y0: U32) -> Bool:
  Bool.and(U32.is_le(s, 16),
    Bool.and(U32.is_le(48, y0), U32.is_le((y0 + s : U32), 112)))

def is_flat(+d: Nat, +x0: U32, +y0: U32, +g: Game) -> Bool:
  match g:
    case Won{score}:
      True{}
    case Defeat{score}:
      True{}
    case Play{bx, by, dx, dy, px, left, right, mask, score, lives}:
      +s = U32.shln(1, d)
      Bool.and(outside(x0, y0, s, bx, by, 8, 8),
        Bool.or(single_cell(s, y0), outside(x0, y0, s, px, 480, 72, 8)))

def draw(+d: Nat, flat: Bool, +x0: U32, +y0: U32, +g: Game) -> Image:
  match d:
    case 0n:
      Pix{color(x0, y0, g)}
    case 1n+e:
      match flat:
        case True{}:
          Pix{color(x0, y0, g)}
        case False{}:
          +h = U32.shln(1, e)
          +x1 = (x0 + h : U32)
          +y1 = (y0 + h : U32)
          tl tr bl br = draw(e, is_flat(e, x0, y0, g), x0, y0, g)
            draw(e, is_flat(e, x1, y0, g), x1, y0, g)
            draw(e, is_flat(e, x0, y1, g), x0, y1, g)
            draw(e, is_flat(e, x1, y1, g), x1, y1, g)
          Qua{tl, tr, bl, br}

def view(g: Game) -> Game & Image:
  +g2 = g
  (g2, draw(9n, is_flat(9n, 0, 0, g2), 0, 0, g2))
