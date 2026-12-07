# Lesson 2 — datatypes: tagged unions (std::variant / sealed interface)
# New: type X is Data: / is Type:   Name{field: T}   match K{x}:   +field
# Run: wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && ~/.bend/bin/bend exercises/02_types.bend"

import Base

# --- Example 1: sum type --------------------------------------------------
# Constructors build values, match opens them — every case required.
# `is Data:` allows copying with +; `is Type:` never allows it.

type Shape is Data:
  Circle{r: U32}
  Square{s: U32}

def area(x: Shape) -> U32:
  match x:
    case Circle{+r}:          # +r: r used twice below
      (3 * r * r : U32)
    case Square{+s}:
      (s * s : U32)

# --- Example 2: recursive datatype ------------------------------------------
# A datatype may mention itself. Each field used once: no + anywhere.
# Recursing into l/r is structurally decreasing by construction.

type Tree is Data:
  Leaf{v: U32}
  Node{l: Tree, r: Tree}

def tree_sum(t: Tree) -> U32:
  match t:
    case Leaf{v}:
      v
    case Node{l, r}:
      (tree_sum(l) + tree_sum(r) : U32)

# --- Example 3: products (pairs) ---------------------------------------------
# (a, b) builds, type is `A & B`. A destructuring let IS a match: it only
# opens parameters and pattern-bound vars, never computed values.

def pick_pair(a: U32, b: U32, c: Bool) -> U32 & U32:
  match c:
    case True{}:
      (b, a)
    case False{}:
      (a, b)

def sorted_pair(+a: U32, +b: U32) -> U32 & U32:
  pick_pair(a, b, (a >= b : U32))

def show_pair(p: U32 & U32) -> String:
  (lo, hi) = p                 # legal: p is a parameter
  "min=" ++ U32.show(lo) ++ " max=" ++ U32.show(hi)

def describe() -> String:
  show_pair(sorted_pair(9, 4)) # `(lo, hi) = sorted_pair(9, 4)` would be refused

# ======================================================================
# TASKS
# ======================================================================

# TASK 1 — a domain enum (enums-with-methods are this, exhaustiveness
#   compiler-checked)                                             DONE
#   type Suit is Data:  Hearts{} Spades{} Clubs{} Diamonds{}
#   def suit_symbol(s: Suit) -> String                  # "H" "S" "C" "D"

# TASK 2 — total division. Bend errors are values, not exceptions;
#   Base's Maybe/Result are exactly this shape, generalized.
#   type SafeDiv is Data:  Ok{q: U32}  DivZero{}
#   def safe_div(a: U32, b: U32) -> SafeDiv
#   def show_div(d: SafeDiv) -> String                  # "Ok 5", "DivZero"
#   safe_div(10, 0) is DivZero{};  safe_div(7, 2) carries 3

# TASK 3 — folds over Tree (JSON, filesystems, syntax: all trees)
#   def tree_count(t: Tree) -> U32      # number of leaves
#   def tree_depth(t: Tree) -> U32      # leaf: 1; node: 1 + deeper side
#   def tree_max(t: Tree) -> U32        # largest leaf value

# TASK 4 — rebuild instead of fold: consume the parts, emit a new tree
#   def tree_mirror(t: Tree) -> Tree    # swap l/r at every node
#   comment your verdict: does the parameter need +?
#   (one day you'll prove mirror(mirror(t)) == t — keep it provable)

# When all tests print their expects: Lesson 3 = quantities.

# ======================================================================
# YOUR WORK
# ======================================================================

type Suit is Data:
  Hearts{}
  Spades{}
  Clubs{}
  Diamonds{}

def suit_symbol(s: Suit) -> String:
    match s:
    case Hearts{}:
        "H"
    case Spades{}:
        "S"
    case Clubs{}:
        "C"
    case Diamonds{}:
        "D"

type SafeDiv is Data:
    Ok{q: U32}
    DivZero{}

# --- test harness ---------------------------------------------------------
# Harness helper (not part of any task)

def show_tree(t: Tree) -> String:
  match t:
    case Leaf{v}:
      "Leaf " ++ U32.show(v)
    case Node{l, r}:
      "(Node " ++ show_tree(l) ++ " " ++ show_tree(r) ++ ")"

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("area(Circle) = " ++ U32.show(area(Circle{5})))
    IO.print("area(Square) = " ++ U32.show(area(Square{5})))
    +t : Tree = Node{Leaf{1}, Node{Leaf{2}, Leaf{3}}}  # +t: read twice below
    IO.print("tree_sum     = " ++ U32.show(tree_sum(t)))
    IO.print("tree_shape   = " ++ show_tree(t))
    IO.print(describe())
    IO.print("Symbol of Diamond = " ++ suit_symbol(Diamonds{}))
    IO.print("Symbol of Hearts = " ++ suit_symbol(Hearts{}))
    IO.print("Symbol of Clubs = " ++ suit_symbol(Clubs{}))
    IO.print("Symbol of Spades = " ++ suit_symbol(Spades{}))
    # --- TASK 2 tests ---
    #IO.print("safe_div(10, 0) = " ++ show_div(safe_div(10, 0))) # expect: DivZero
    #IO.print("safe_div(7, 2)  = " ++ show_div(safe_div(7, 2)))  # expect: Ok 3
    # --- TASK 3 tests: expect 3 / 3 / 7 ---
    #IO.print("tree_count = " ++ U32.show(tree_count(Node{Leaf{7}, Node{Leaf{2}, Leaf{5}}})))
    #IO.print("tree_depth = " ++ U32.show(tree_depth(Node{Leaf{7}, Node{Leaf{2}, Leaf{5}}})))
    #IO.print("tree_max   = " ++ U32.show(tree_max(Node{Leaf{7}, Node{Leaf{2}, Leaf{5}}})))
    # --- TASK 4 test ---
    #IO.print("mirrored   = " ++ show_tree(tree_mirror(Node{Leaf{1}, Node{Leaf{2}, Leaf{3}}})))
    #   expect: mirrored   = (Node (Node Leaf 2 Leaf 3) Leaf 1)
