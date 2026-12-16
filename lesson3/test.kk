// Tests for lesson3/exercise.kk.   Run:  ./run lesson3/test
import lib/check
import lesson3/exercise

fun main()
  println("Exercise 3.1: to-either")
  check("to-either { 1 + 2 }", to-either { 1 + 2 }, Right(3))
  check("to-either { fail(\"boom\"); 1 }",
        to-either { fail("boom"); 1 }, Left("boom"))
  check("the rest after fail is discarded",
        to-either { fail("first"); fail("second"); 1 }, Left("first"))
  check("nested: inner handler catches",
        to-either { to-either { fail("inner"); 1 } }, Right(Left("inner")))

  println("Exercise 3.2: sum-div")
  check("sum-div([(10,2),(9,3)])",
        to-either { sum-div([(10, 2), (9, 3)]) }, Right(8))
  check("sum-div([])", to-either { sum-div([]) }, Right(0))
  check("sum-div([(1,1),(5,0)])",
        to-either { sum-div([(1, 1), (5, 0)]) }, Left("division by zero: 5/0"))
  check("sum-div stops at the first zero",
        to-either { sum-div([(1, 1), (5, 0), (7, 0)]) }, Left("division by zero: 5/0"))

  println("Exercise 3.3: all-results")
  check("all-results { flip() }", all-results { flip() }, [True, False])
  check("all-results { 42 }", all-results { 42 }, [42])
  check("all-results { dead-end() }",
        all-results { val x : int = dead-end(); x }, [])
  check("all-results { if flip() then dead-end() else 2 }",
        all-results { if flip() then dead-end() else 2 }, [2])
  check("all-results { (flip(), flip()) }",
        all-results { (flip(), flip()) },
        [(True, True), (True, False), (False, True), (False, False)])

  println("Exercise 3.4: pick")
  check("all-results { pick([1,2,3]) }", all-results { pick([1, 2, 3]) }, [1, 2, 3])
  check("all-results { pick([]) }", all-results { pick([] : list<int>) }, [])
  check("pairs that sum to 4",
        all-results
          val x = pick([1, 2, 3])
          val y = pick([1, 2, 3])
          if x + y == 4 then (x, y) else dead-end()
        , [(1, 3), (2, 2), (3, 1)])

  println("Exercise 3.5: first-result")
  check("first-result { flip() }", first-result { flip() }, Just(True))
  check("first-result { if flip() then dead-end() else 2 }",
        first-result { if flip() then dead-end() else 2 }, Just(2))
  check("first-result { dead-end() }",
        first-result { val x : int = dead-end(); x }, Nothing)
  check("first pair with product 6",
        first-result
          val x = pick(list(1, 5))
          val y = pick(list(1, 5))
          if x * y == 6 then (x, y) else dead-end()
        , Just((2, 3)))
  var runs := 0
  val r = first-result
    val b = flip()
    runs := runs + 1
    b
  check("result when True succeeds", r, Just(True))
  check("False branch not explored when True succeeds (runs)", runs, 1)
