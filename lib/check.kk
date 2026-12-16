// A tiny test helper used by every lesson's test.kk.
// You don't need to read this yet -- just use `check(...)` in tests.
module lib/check

pub fun check(name : string, actual : a, expected : a,
              ?(==) : (a, a) -> bool, ?show : a -> string) : console ()
  if actual == expected then
    println("  PASS  " ++ name)
  else
    println("  FAIL  " ++ name)
    println("        expected: " ++ expected.show)
    println("        actual:   " ++ actual.show)
