// Tests for lesson2/exercise.kk.   Run:  ./run lesson2/test
import lib/check
import lesson2/exercise

fun main()
  println("Exercise 2.1: ask-from-list")
  check("ask-from-list([5,6]) { [ask(),ask(),ask()] }",
        ask-from-list([5, 6]) { [ask(), ask(), ask()] }, [5, 6, 0])
  check("ask-from-list([]) { ask() }",
        ask-from-list([]) { ask() }, 0)
  check("ask-from-list([1,2,3]) { ask() - ask() }  (left to right)",
        ask-from-list([1, 2, 3]) { ask() - ask() }, -1)
  check("nested: the inner handler wins",
        ask-from-list([1, 2]) { [ask(), ask-from-list([10]) { ask() }, ask()] },
        [1, 10, 2])

  println("Exercise 2.2: ask-many")
  check("ask-many(2) over [1,2,3]",
        ask-from-list([1, 2, 3]) { ask-many(2) }, [1, 2])
  check("ask-many(4) over [1,2]",
        ask-from-list([1, 2]) { ask-many(4) }, [1, 2, 0, 0])
  check("ask-many(0)",
        ask-from-list([1, 2]) { ask-many(0) }, [])
  check("ask-many(2) leaves the rest for later",
        ask-from-list([1, 2, 3]) { (ask-many(2), ask()) }, ([1, 2], 3))

  println("Exercise 2.3: sum-until-zero")
  check("sum-until-zero over [3,4,5]",
        ask-from-list([3, 4, 5]) { sum-until-zero() }, 12)
  check("sum-until-zero over []",
        ask-from-list([]) { sum-until-zero() }, 0)
  check("sum-until-zero stops at the first 0",
        ask-from-list([1, 0, 100]) { (sum-until-zero(), ask()) }, (1, 100))

  println("Exercise 2.4: collect")
  check("collect { emit a; emit b; 42 }",
        collect { emit("a"); emit("b"); 42 }, (42, ["a", "b"]))
  check("collect with no emits",
        collect { "done" }, ("done", []))
  check("nested collect: inner handler takes inner emits",
        collect { emit("outer1"); val r = collect { emit("inner") }; emit("outer2"); r },
        (((), ["inner"]), ["outer1", "outer2"]))

  println("Exercise 2.5: ask-counter")
  check("collect { ask-counter { ask() + ask() } }",
        collect { ask-counter { ask() + ask() } }, (3, ["ask #1", "ask #2"]))
  check("ask-counter with no asks",
        collect { ask-counter { 7 } }, (7, []))
  check("emit happens before the answer is used",
        collect { ask-counter { val x = ask(); emit("got " ++ x.show); x } },
        (1, ["ask #1", "got 1"]))
  check("ask-counter combined with ask-many",
        collect { ask-counter { ask-many(3) } },
        ([1, 2, 3], ["ask #1", "ask #2", "ask #3"]))
