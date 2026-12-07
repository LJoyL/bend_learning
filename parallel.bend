import Base

# Computes 2^d by splitting the work in a tree, one leaf per unit.
def pow2(+d: Nat) -> U32:
  match d:
    case 0n:
      1
    case 1n+p:
      a b = pow2(p) pow2(p) # parallel call
      (a + b : U32)

def main() -> IO(Unit):
  result = pow2!(20n) # `!` runs on GPU (falls back to parallel CPU without one)
  IO.print("2^20 = " ++ U32.show(result))
