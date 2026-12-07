# ======================================================================
# Lesson 1 — Functions, literals, recursion, branching
# ======================================================================
# Run me:  wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && bend exercises/01_basics.bend"
#
# Coming from C/Java/Python, the three habits to build here:
#   1. Every type is written out. Nothing is inferred.
#   2. Math must name its type: `(a + b : U32)` — there is no "int".
#   3. There are no loops and no `if`. Recursion + `match` replace both.

import Base

# --- Example 1: a def, and annotated arithmetic -----------------------
# `(x * 2 : U32)` means "call U32.mul on x and 2". Bare `x * 2` is refused.

def double(x: U32) -> U32:
  (x * 2 : U32)

# --- Example 2: Nat, recursion, and the successor pattern -------------
# `Nat` is a built-in natural number with literals 0n, 1n, 2n...
# You destructure it with two cases, like a linked list of successors:
#     case 0n:      (it's zero)
#     case 1n+p:    (it's "one plus p", binding p to the smaller number)
# Bend PROVES every def terminates: in a recursive call, the argument
# that shrinks must come first. Here `p` is smaller than `n`.
# One twist vs. other languages: values are AFFINE — each variable may
# be used at most once. We read `n` AND recurse on `p` (a part of `n`),
# which is two uses, so `n` must be declared reusable with `+`.
# Full story on quantities in Lesson 3; for now, just know `+` = "may
# be copied" and it only works on `Data` types like Nat and U32.

def sum_to(+n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      (n + sum_to(p) : Nat)

# --- Example 3: "if" doesn't exist; match on True{}/False{} -----------
# Booleans are just a two-constructor datatype: True{} and False{}.

def choose(n: Nat, empty_msg: String, full_msg: String) -> String:
  match n:                    # legal: `n` is a parameter
    case 0n:
      empty_msg
    case 1n+p:
      full_msg

def pick(n: Nat) -> String:
  choose(n, "empty", "not empty")   # NOT `match is_zero(n):` — a computed
                                    # value can't be matched directly; you
                                    # pass it to a helper that matches on
                                    # its own parameter. That's choose().

# --- main: return IO(Unit) to run effects -----------------------------
# Inside `do IO<Unit>:`, each line is a step; `++` joins Strings.



# ======================================================================
# Your turn. Write each def below, uncomment it, and re-run the file.
# Keep main as it is and add new IO.print lines to test yours.
# ======================================================================

# TASK 1 — square, using U32 arithmetic.
# def square(x: U32) -> U32:
#   ???

def square(+x: U32) -> U32:
    (x * x : U32)

# TASK 2 — factorial on Nat.
#   fact(0n) is 1n;  fact(1n+p) is n * fact(p).
#   Hint: you'll read `n` AND recurse on `p` — that's two uses of `n`,
#   so look at how sum_to above declares its parameter.
# def fact(n: Nat) -> Nat:
#   ???

def fact(+n: Nat) -> Nat:
    match n:
    case 0n:
        1n
    case 1n+p:
        (n * fact(p) : Nat) 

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

def pick_max(a: U32, b: U32, c: Bool) -> U32:
    match c:
    case True{}:
        a
    case False{}:
        b

def my_max(+a: U32, +b: U32) -> U32:
    (pick_max(a, b, (a >= b : U32)))

# When all three print correct values, you've got the core loop of
# everyday Bend. Next lesson: your own datatypes (02_types.bend).

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("double(21)  = " ++ U32.show(double(21)))
    IO.print("sum_to(10n) = " ++ Nat.show(sum_to(10n)))
    IO.print("pick(0n)    = " ++ pick(0n))
    IO.print("pick(3n)    = " ++ pick(3n))
    IO.print("square(7)   = " ++ U32.show(square(7)))
    IO.print("fact(5n)    = " ++ Nat.show(fact(5n)))
    IO.print("my_max(3,9) = " ++ U32.show(my_max(3, 9)))
