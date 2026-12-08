# Proofs for LAWS.bend. `bend PROOF.bend` is the gate: it must print
# ALL PROOFS CHECK. Each law holds by computation — both sides of every
# equality normalize to the same term, so `{==}` closes them. The two
# absorbing laws hold for a symbolic score `s`: step never inspects it.
import Base
import ./LAWS.bend as Laws
import ./breakout.bend as B

def Laws.won_absorbing(s):
  {==}

def Laws.defeat_absorbing(s):
  {==}

def Laws.no_instant_win():
  {==}

def Laws.idle_breaks_nothing():
  {==}

def Laws.idle_costs_no_life():
  {==}
