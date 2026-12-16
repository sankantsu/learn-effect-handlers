// Tests for lesson5/exercise.kk.   Run:  ./run lesson5/test
import lib/check
import lesson5/exercise

val bst1 = Branch(Branch(Empty, 1, Empty), 2, Branch(Empty, 3, Branch(Empty, 4, Empty)))
val bst2 = Branch(Branch(Branch(Empty, 1, Empty), 2, Branch(Empty, 3, Empty)), 4, Empty)
val bst3 = Branch(Branch(Empty, 1, Empty), 2, Branch(Empty, 5, Empty))

// A producer that yields nothing.
fun nothing() : yield<int> ()
  ()

// Drain a step into a list, using only `next`.
fun steps-to-list(s : step<a, <div|e>>) : <div|e> list<a>
  match s
    Done -> []
    Yielded(x, next, _) -> Cons(x, steps-to-list(next()))

fun main()
  println("Exercise 5.1: gen-to-list")
  check("gen-to-list { count-up(3) }", gen-to-list { count-up(3) }, [0, 1, 2])
  check("gen-to-list { nothing() }", gen-to-list { nothing() }, [])
  check("gen-to-list of strings",
        gen-to-list { yield("a"); yield("b") }, ["a", "b"])

  println("Exercise 5.2: inorder")
  check("inorder(bst1)", gen-to-list { inorder(bst1) }, [1, 2, 3, 4])
  check("inorder(bst2)", gen-to-list { inorder(bst2) }, [1, 2, 3, 4])
  check("inorder(Empty)", gen-to-list { inorder(Empty) }, [])

  println("Exercise 5.3: first-where")
  check("first-where(>2, count-up(1000000))",
        first-where(fn(x) x > 2, { count-up(1000000) }), Just(3))
  check("first-where(>10, count-up(5))",
        first-where(fn(x) x > 10, { count-up(5) }), Nothing)
  check("first-where on a tree",
        first-where(fn(x) x % 2 == 0, { inorder(bst1) }), Just(2))
  var produced := 0
  val r = first-where(fn(x) x >= 2)
    for(0, 9) fn(i)
      produced := produced + 1
      yield(i)
  check("first-where(>=2) result", r, Just(2))
  check("first-where stops the producer (values produced)", produced, 3)

  println("Exercise 5.4: to-step")
  check("to-step { count-up(3) }", steps-to-list(to-step { count-up(3) }), [0, 1, 2])
  check("to-step { nothing() }", steps-to-list(to-step { nothing() }), [])
  var ran := 0
  val s = to-step
    ran := ran + 1
    yield(1)
    ran := ran + 1
    yield(2)
  check("creating the step runs up to the first yield", ran, 1)
  match s
    Yielded(v, next, _) ->
      check("first value", v, 1)
      match next()
        Yielded(v2, _, _) -> check("second value", v2, 2)
        Done -> check("second value", 0, 2)
      check("next() runs up to the following yield", ran, 2)
    Done -> check("first value", 0, 1)
  var cleaned := 0
  val s2 = to-step
    with finally { cleaned := cleaned + 1 }
    count-up(5)
  match s2
    Yielded(_, next, _) ->
      match next()
        Yielded(_, _, close) ->
          check("no cleanup while the generator is alive", cleaned, 0)
          close()
          check("close() runs the cleanup once", cleaned, 1)
        Done -> check("close() runs the cleanup once", -1, 1)
    Done -> check("close() runs the cleanup once", -1, 1)

  println("Exercise 5.5: same-elements / same-inorder")
  check("same-elements: equal",
        same-elements(to-step { count-up(3) }, to-step { yield(0); yield(1); yield(2) }), True)
  check("same-elements: different value",
        same-elements(to-step { count-up(3) }, to-step { yield(0); yield(7); yield(2) }), False)
  check("same-elements: different length",
        same-elements(to-step { count-up(3) }, to-step { count-up(4) }), False)
  check("same-elements: both empty",
        same-elements(to-step { count-up(0) }, to-step { count-up(0) }), True)
  var too-far := False
  val d = same-elements(to-step { yield(1); yield(2); too-far := True; yield(3) },
                        to-step { yield(1); yield(9); too-far := True; yield(3) })
  check("same-elements: stops at the first difference (result)", d, False)
  check("same-elements: stops at the first difference (no extra work)", too-far, False)
  check("same-inorder(bst1, bst2): same values, different shapes",
        same-inorder(bst1, bst2), True)
  check("same-inorder(bst1, bst3)", same-inorder(bst1, bst3), False)

  println("Exercise 5.6: take-steps")
  check("take-steps(2, count-up(5))", take-steps(2, to-step { count-up(5) }), [0, 1])
  check("take-steps(10, count-up(3))", take-steps(10, to-step { count-up(3) }), [0, 1, 2])
  var c1 := 0
  val t1 = take-steps(2, to-step { with finally { c1 := c1 + 1 }; count-up(5) })
  check("take-steps(2) result", t1, [0, 1])
  check("take-steps(2) closes the generator: cleanup ran once", c1, 1)
  var c2 := 0
  val t2 = take-steps(10, to-step { with finally { c2 := c2 + 1 }; count-up(3) })
  check("take-steps(10) on 3 values", t2, [0, 1, 2])
  check("ran to the end: cleanup ran once", c2, 1)
  var c3 := 0
  val t3 = take-steps(0, to-step { with finally { c3 := c3 + 1 }; count-up(3) })
  check("take-steps(0)", t3, [])
  check("take-steps(0) still closes: cleanup ran once", c3, 1)
