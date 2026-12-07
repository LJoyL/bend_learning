# Lesson 4 — arrays, and the Base library (List, Maybe)
# New: [v : U32*n]   a[i] <- v   match ALeaf{}/ANode{}   Nil{}/Con{}   None{}/Some{}
# Run: wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend && ~/.bend/bin/bend exercises/l4_data.bend"

import Base

# --- Example 1: an Array is a quadtree you can fold --------------------------
# Array<U32> has constructors: ALeaf{value} and ANode{xs, ys} — same fold
# shape as Lesson 2's Tree. Create with [v : U32*n], n a power of two;
# indexes wrap around. Array is Type: mutation stays pure because a write
# returns the array (single owner, in-place). In a def body, a statement
# `a[i] <- v` rebinds a automatically.

def sum_arr(a: Array<U32>) -> U32:
  match a:
    case ALeaf{x}:
      x
    case ANode{xs, ys}:
      (sum_arr(xs) + sum_arr(ys) : U32)

def sample_arr() -> Array<U32>:          # slots: 6, 0, 9, 0
  c = [0 : U32*4n]
  c[0] <- 6
  c[2] <- 9
  c

# --- Example 2: a read hands back (array, value) ------------------------------
# Array.get returns the element BESIDE the array, so the array never
# disappears. A pair can only be unpacked where it is a parameter.

def show_got(p: Array<U32> & U32) -> String:
  (_, v) = p
  U32.show(v)

# --- Example 3: List and Maybe — datatypes Base already ships -----------------
# List: Nil{} / Con{head, tail}.  Maybe: None{} / Some{v} — the SafeDiv
# shape you wrote in Lesson 2, generalized and named.
# Print more with:  bend base List   /   bend base Maybe   /   bend base U32

def list_len(xs: List<U32>) -> U32:
  match xs:
    case Nil{}:
      0
    case Con{h, t}:
      (1 + list_len(t) : U32)

def maybe_demo(m: Maybe<&2, U32>) -> String:
  match m:
    case Some{v}:
      "Some " ++ U32.show(v)
    case None{}:
      "None"

# ======================================================================
# TASKS
# ======================================================================
# Your turn. Uncomment each skeleton, fill the ???, re-run. Test prints
# at the bottom show the expected values once your defs exist.

# TASK 1 — write the same value into slots 0 and 1.
#   Expect: after set_both on [0 : U32*4n] with 9, sum is 18
# def set_both(a: Array<U32>, v: U32) -> Array<U32>:
#   ???

# TASK 2 — biggest value in the array, folding ALeaf/ANode.
#   Expect: arr_max(sample_arr()) is 9
# def arr_max(a: Array<U32>) -> U32:
#   ???

# TASK 3 — the Base version of your Lesson 2 SafeDiv consumer: a Maybe
#   that must answer with A value either way.
#   Expect: or_default(U32.read("42"), 0) is 42; or_default(U32.read("x9"), 7) is 7
# def or_default(m: Maybe<&2, U32>, d: U32) -> U32:
#   ???

# TASK 4 — biggest value in a List, or None{} if the list is empty.
#   Expect: on [1, 9, 4] it is Some 9; on [] it is None
#   Hint: the recursion's answer needs inspecting — and match only sees
#   parameters. You have seen the fix.
# def list_max(xs: List<U32>) -> Maybe<&2, U32>:
#   ???

# When all tests print their expects: Lesson 5 = IO & monads.

# --- test harness ---------------------------------------------------------
# Harness helpers (not part of any task): sum_arr, sample_arr, show_got

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("sum(sample)  = " ++ U32.show(sum_arr(sample_arr())))              # 15
    IO.print("read slot 0  = " ++ show_got(Array.get(U32, sample_arr(), 0)))    # 6
    IO.print("list_len     = " ++ U32.show(list_len([1, 2, 3, 4])))             # 4
    IO.print("maybe_demo   = " ++ maybe_demo(U32.read("42")) ++ " / " ++ maybe_demo(U32.read("x9")))
    # === TESTS BEGIN ===
    #IO.print("set_both   = " ++ U32.show(sum_arr(set_both([0 : U32*4n], 9))))            # expect: 18
    #IO.print("arr_max    = " ++ U32.show(arr_max(sample_arr())))                          # expect: 9
    #IO.print("or_default = " ++ U32.show(or_default(U32.read("42"), 0)) ++ " / " ++ U32.show(or_default(U32.read("x9"), 7)))  # expect: 42 / 7
    #IO.print("list_max   = " ++ U32.show(or_default(list_max([1, 9, 4]), 0)) ++ " / " ++ U32.show(or_default(list_max([]), 0)))  # expect: Some9 path / None path
    # === TESTS END ===
