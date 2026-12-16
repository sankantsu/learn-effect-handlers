// Tests for lesson1/exercise.kk.   Run:  ./run lesson1/test
import lib/check
import lesson1/exercise

fun main()
  println("Exercise 1.1: my-sum")
  check("my-sum([1,2,3])", my-sum([1, 2, 3]), 6)
  check("my-sum([])", my-sum([]), 0)
  check("my-sum([-4,4,10])", my-sum([-4, 4, 10]), 10)

  println("Exercise 1.2: fib")
  check("fib(0)", fib(0), 0)
  check("fib(1)", fib(1), 1)
  check("fib(2)", fib(2), 1)
  check("fib(10)", fib(10), 55)

  println("Exercise 1.3: safe-div")
  check("safe-div(7, 2)", safe-div(7, 2), Just(3))
  check("safe-div(7, 0)", safe-div(7, 0), Nothing)
  check("safe-div(0, 5)", safe-div(0, 5), Just(0))

  println("Exercise 1.4: count-if")
  check("count-if([1,5,2,8], >3)", count-if([1, 5, 2, 8], fn(x) x > 3), 2)
  check("count-if([], ...)", count-if([], fn(x : int) x > 3), 0)
  var seen := []
  val n = count-if([3, 1, 4, 1, 5], fn(x)
    seen := Cons(x, seen)
    x == 1
  )
  check("count-if with effectful pred: result", n, 2)
  check("count-if calls pred once per element, left to right",
        seen.reverse, [3, 1, 4, 1, 5])

  println("Exercise 1.5: my-last")
  check("my-last([1,2,3])", my-last([1, 2, 3]), Just(3))
  check("my-last([7])", my-last([7]), Just(7))
  check("my-last([])", my-last([] : list<int>), Nothing)
