# Game laws — the human's spec. PROOF.bend must prove every claim here.
# These are computation-checkable equalities: bend normalizes both sides
# and demands they are the same term.
import Base
import ./breakout.bend as B

# LAW: a finished game never resumes — the end states are absorbing.
law won_absorbing:
  for s: U32
  {B.step(B.Won{s}) == B.Won{s} : B.Game}

law defeat_absorbing:
  for s: U32
  {B.step(B.Defeat{s}) == B.Defeat{s} : B.Game}

# LAW: you can't win instantly — one idle frame from the start is not a win.
law no_instant_win:
  {B.is_won(B.step(B.init())) == False{} : Bool}

# LAW: an idle frame breaks no brick (the bitmask is untouched)...
law idle_breaks_nothing:
  {B.mask_of(B.step(B.init())) == 4294967295 : U32}

# LAW: ...and costs no life. This one caught a real bug: the first `step`
# decremented lives every frame, not only on a miss.
law idle_costs_no_life:
  {B.lives_of(B.step(B.init())) == 3 : U32}
