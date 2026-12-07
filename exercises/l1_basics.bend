# Lesson 1 — functions, literals, recursion, branching
# New: full type annotations   (expr : T) math   match 0n / 1n+p   True{}/False{}
# Code goes between WORK BEGIN/END; publish.ps1 strips it before pushing to main.
# Run: wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && ~/.bend/bin/bend exercises/l1_basics.bend"

import Base

# --- Example 1: def, annotated arithmetic ---------------------------------
# `(x * 2 : U32)` calls U32.mul. Bare `x * 2` is refused: nothing is inferred.

def double(x: U32) -> U32:
  (x * 2 : U32)

# --- Example 2: Nat recursion, the successor pattern ------------------------
# Nat destructures like a list of successors: case 0n / case 1n+p.
# A recursive argument must be a matched-out smaller part of a parameter —
# that's the termination proof. Values are affine (use <= 1x): reading n AND
# recursing on its part p are two uses, so n is declared reusable: +n.

def sum_to(+n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      (n + sum_to(p) : Nat)

# --- Example 3: no if; match True{}/False{}; computed values can't match ----
# match only opens parameters/pattern-bound vars. To branch on a computed
# value, pass it to a helper that matches its own parameter.

def choose(n: Nat, empty_msg: String, full_msg: String) -> String:
  match n:
    case 0n:
      empty_msg
    case 1n+p:
      full_msg

def pick(n: Nat) -> String:
  choose(n, "empty", "not empty")

# ======================================================================
# Your turn. Write each def below, uncomment it, and re-run the file.
# Keep main as it is and add new IO.print lines to test yours.
# ======================================================================
 
# TASK 1 — square, using U32 arithmetic.
# def square(x: U32) -> U32:
#   ???
 
 
# TASK 2 — factorial on Nat.
#   fact(0n) is 1n;  fact(1n+p) is n * fact(p).
#   Hint: you'll read `n` AND recurse on `p` — that's two uses of `n`,
#   so look at how sum_to above declares its parameter.
# def fact(n: Nat) -> Nat:
#   ???
 
 
# TASK 3 — max of two U32s WITHOUT any comparison helper from Base.
#   Hint 1: `(a >= b : U32)` computes a Bool, but you can't `match` on a
#   computed value — so write a helper `pick_max(a: U32, b: U32, c: Bool)`
#   that matches on its own `c` parameter (cases: True{}/False{}), and
#   call it from my_max.
#   Hint 2: in my_max, `a` is used twice (in the compare and in the call).
# def pick_max(a: U32, b: U32, c: Bool) -> U32:
#   ???
# def my_max(a: U32, b: U32) -> U32:
#   ???
 
 
# When all three print correct values, you've got the core loop of
# everyday Bend. Next lesson: your own datatypes (02_types.bend).

# --- test harness ---------------------------------------------------------

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("double(21)  = " ++ U32.show(double(21)))
    IO.print("sum_to(10n) = " ++ Nat.show(sum_to(10n)))
    IO.print("pick(0n)    = " ++ pick(0n))
    IO.print("pick(3n)    = " ++ pick(3n))
    # === TESTS BEGIN ===
    #IO.print("square(7)   = " ++ U32.show(square(7)))      # expect: 49
    #IO.print("fact(5n)    = " ++ Nat.show(fact(5n)))       # expect: 120
    #IO.print("my_max(3,9) = " ++ U32.show(my_max(3, 9)))   # expect: 9
    # === TESTS END ===
