# Lesson 3 — quantities: how many times a name may be used
# New: -x erased   +x = v   is Type (never copyable)   closures are Type
# Run: wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && ~/.bend/bin/bend exercises/l3_quantities.bend"

import Base
import ./l2_types.bend as L2

# --- Example 1: the three quantities on binders -----------------------------
# `-x` erased: visible to the checker, deleted at runtime — the body may
# not touch it at all. Plain: affine, use <= 1x (dropping is free).
# `+x` reusable: copyable, but only if the type is Data.

def show_q(-ghost: String, once: U32, +twice: U32) -> String:
  U32.show(once) ++ "/" ++ U32.show(twice) ++ "/" ++ U32.show(twice)

# --- Example 2: closures are Type — call them once ---------------------------
# A def name (top-level) may be called freely; a closure value is affine.
# `+f` cannot rescue a double call: + requires Data, and functions are
# Type.

def apply(f: U32 -> U32, x: U32) -> U32:
  f(x)                          # f used once: fine

def inc(x: U32) -> U32:
  (x + 1 : U32)

def inc_twice(x: U32) -> U32:
  inc(inc(x))                   # top-level def: unlimited calls

# def apply_twice(f: U32 -> U32, x: U32) -> U32:
#   f(f(x))                     # refused: f is a closure (Type)

# --- Example 3: + on a local, and the free drop --------------------------------
# A reusable LOCAL is made with `+y = v`. Here x is read exactly once (on
# the right of =); the + goes on y, the name we intend to use twice.

def square_of_succ(x: U32) -> U32:
  +y = (x + 1 : U32)
  (y * y : U32)

def keep_first(a: U32, b: U32) -> U32:
  a                             # b unused: dropping is always free

# ======================================================================
# TASKS
# ======================================================================
# Your turn. Uncomment each skeleton, fill the ???, re-run. Test prints
# at the bottom show the expected values once your defs exist.

# TASK 1 — compose: use g once, then f once, like pipes.
#   Expect: compose(x => (x + 2 : U32), x => (x * 3 : U32), 1) is 5
# def compose(f: U32 -> U32, g: U32 -> U32, x: U32) -> U32:
#   ???
#   Then write twice(f: U32 -> U32, x: U32) -> U32 = f(f(x)). It should
#   be refused: answer in a comment what blocks it, and add a version
#   that compiles using top-level defs.

# TASK 2 — cube. Constraint: the parameter quantity is LOCKED, no + on x.
#   Expect: cube(3) is 27
# def cube(x: U32) -> U32:
#   ???

# TASK 3 — prove that + demands Data. Write these three; then write a
#   fourth def that uses `+t: Token` twice and quote the refusal in a
#   comment.
# type Token is Type:
#   T{n: U32}
# def make_token(n: U32) -> Token:
#   ???
# def token_value(t: Token) -> U32:
#   ???

# TASK 4 — reuse L2: build a string from L2.tree_sum(t) and
#   L2.show_tree(t) of the SAME tree. Report which quantity the
#   parameter ends up needing, and why.
#   Expect on Node{Leaf{1}, Node{Leaf{2}, Leaf{3}}}:
#     sum=6 shape=(Node Leaf 1 (Node Leaf 2 Leaf 3))
# def tree_info(t: L2.Tree) -> String:
#   ???

# When all tests print their expects: Lesson 4 = arrays & the Base library.

# --- test harness ---------------------------------------------------------

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("quantities   = " ++ show_q("gone", 1, 2))                       # 1/2/2
    IO.print("apply        = " ++ U32.show(apply(x => (x + 1 : U32), 3)))    # 4
    IO.print("inc_twice    = " ++ U32.show(inc_twice(3)))                     # 5
    IO.print("sq_of_succ   = " ++ U32.show(square_of_succ(3)))                # 16
    IO.print("keep_first   = " ++ U32.show(keep_first(1, 2)))                 # 1
    # === TESTS BEGIN ===
    #IO.print("compose   = " ++ U32.show(compose(x => (x + 2 : U32), x => (x * 3 : U32), 1)))  # expect: 5
    #IO.print("cube      = " ++ U32.show(cube(3)))        # expect: 27
    #IO.print("token     = " ++ U32.show(token_value(make_token(7))))  # expect: 7
    #IO.print("tree_info = " ++ tree_info(L2.Node{L2.Leaf{1}, L2.Node{L2.Leaf{2}, L2.Leaf{3}}}))
    # === TESTS END ===
