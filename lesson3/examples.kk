// =====================================================================
// Lesson 3: `ctl` and `resume` -- handlers that control the continuation
//
// Run me:   ./run lesson3/examples
//
// In lesson 2 every operation was declared with `fun`: the handler
// computes an answer and the caller ALWAYS continues with it.
//
// With `ctl` ("control"), the handler clause gets one extra thing:
//
//   resume : the rest of the computation, from the operation call up to
//            the handler, packaged as a function.
//
// The clause decides what to do with it: call it once, never, twice...
// =====================================================================

// ---------------------------------------------------------------------
// 1. Resume once -- and see what `resume` returns
//
// Run this and read the output carefully. The order of the lines is
// the whole point of this lesson.
// ---------------------------------------------------------------------

effect peek
  ctl peek() : int

fun program() : <peek,console> int
  println("  program: before peek")
  val x = peek()
  println("  program: peek() returned " ++ x.show)
  x + 1

fun verbose-peek(action : () -> <peek,console> int) : console int
  with handler
    ctl peek()
      println("  handler: calling resume(10)")
      val y : int = resume(10)
      println("  handler: resume(10) returned " ++ y.show)
      y * 100
  action()

fun example-once() : console ()
  println("1. resume once")
  val r = verbose-peek(program)
  println("  final result: " ++ r.show)

// Output:
//   program: before peek
//   handler: calling resume(10)
//   program: peek() returned 10       <- resume(10) runs the REST of program
//   handler: resume(10) returned 11   <- ...and returns its final result
//   final result: 1100                <- the clause's result is the handler's
//
// So `resume` is a DELIMITED continuation: "the rest of the computation,
// up to the handler". Calling it runs that rest and gives you back its
// result, and the clause gets the last word.
//
// Compare to your CPS interpreter: `resume` is like `k`, but `k` there
// runs the rest of the WHOLE program and never comes back.

// ---------------------------------------------------------------------
// 2. `fun` is a special case of `ctl`
//
//   fun ask() 42      is the same as      ctl ask() resume(42)
//
// A `fun` clause always resumes exactly once, as its very last step.
// Since nothing happens after the resume, Koka doesn't need to capture
// the continuation at all: it simply returns to the caller, like an
// ordinary function call. That is why `fun` is cheap, and why lesson 2
// felt like ordinary functional programming.
// ---------------------------------------------------------------------

// ---------------------------------------------------------------------
// 3. The `return` clause
//
// A handler can also transform the action's final result:
//
//   return(x) ...     runs when the action finishes normally with x.
//
// The handler's result type is whatever `return` and the operation
// clauses produce -- it can differ from the action's result type.
// ---------------------------------------------------------------------

fun describe(action : () -> <peek|e> int) : e string
  with handler
    return(x : int) "the action returned " ++ x.show   // int -> string
    ctl peek() resume(5)
  action()

fun example-return() : console ()
  println("3. return clause")
  println("  " ++ describe({ peek() * 2 }))

// ---------------------------------------------------------------------
// 4. Resume zero times: abort
//
// `stop()` never returns to its caller, so its result type can be
// ANY type `a` -- like `throw` in other languages.
// ---------------------------------------------------------------------

effect stop
  ctl stop() : a

fun safe-div(x : int, y : int) : stop int
  if y == 0 then stop() else x / y

fun to-maybe(action : () -> <stop|e> a) : e maybe<a>
  with handler
    return(x) Just(x)        // finished normally
    ctl stop() Nothing       // no resume: the rest is thrown away
  action()

fun example-zero() : console ()
  println("4. resume zero times")
  println("  " ++ to-maybe({ safe-div(10, 2) + 1 }).show)
  println("  " ++ to-maybe({ safe-div(10, 0) + 1 }).show)

  // The rest of the computation really is discarded:
  val r = to-maybe
    println("  before stop")
    stop()
    println("  after stop -- never printed")
  println("  " ++ r.show)

// ---------------------------------------------------------------------
// 5. Resume twice: explore both answers
//
// `flip()` returns a bool. The handler resumes the rest of the
// computation TWICE -- once with True, once with False -- and combines
// the two results. Here it counts in how many runs the result is True.
// ---------------------------------------------------------------------

effect flip
  ctl flip() : bool

fun count-true(action : () -> <flip|e> bool) : e int
  with handler
    return(b) if b then 1 else 0
    ctl flip() resume(True) + resume(False)
  action()

fun example-twice() : console ()
  println("5. resume twice")

  // How many of the 4 combinations of two coins have at least one True?
  val n = count-true
    val a = flip()
    val b = flip()
    a || b
  println("  a || b is true in " ++ n.show ++ " of 4 runs")

  // The rest of the program after flip() really runs twice -- watch:
  val m = count-true
    println("  (before flip: printed once)")
    val c = flip()
    println("  (after flip: printed for c = " ++ c.show ++ ")")
    c
  println("  c is true in " ++ m.show ++ " of 2 runs")

// ---------------------------------------------------------------------
// 6. Tracing the control flow of resume-twice
//
// Same as `count-true`, with prints added so you can follow the run.
// Each flip() clause gets a number (clause#1, #2, ...) in the order the
// clauses are entered.
//
// Key rule: a handled computation's value is decided by how it reaches
// the handler:
//   - it FINISHES with x       -> its value is return(x)
//   - it PERFORMS an operation -> its value is that clause's result
// And resume(v) runs the rest of the action AS A HANDLED COMPUTATION
// AGAIN (the handler is still in place), so the same rule applies to it.
// So in clause#1, resume(True) hits the 2nd flip() and returns
// clause#2's result.
//
// As a tree (values flow up, execution is depth-first, True first):
//
//                     clause#1: 2 + 1 = 3      <- the final result
//                  ┌──────┴──────┐
//               a=True         a=False
//            clause#2: 1+1=2  clause#3: 1+0=1
//            ┌───┴───┐        ┌───┴───┐
//          b=T     b=F      b=T     b=F
//        return=1 return=1 return=1 return=0
// ---------------------------------------------------------------------

fun count-true-traced(action : () -> <flip,console> bool) : console int
  var n := 0        // only for numbering clauses in the output
  with handler
    return(b)
      val r = if b then 1 else 0
      println("      return(" ++ b.show ++ ") = " ++ r.show)
      r
    ctl flip()
      n := n + 1
      val me = "clause#" ++ n.show
      println("  " ++ me ++ ": resume(True)")
      val t = resume(True)
      println("  " ++ me ++ ": resume(True) returned " ++ t.show ++ "; now resume(False)")
      val f = resume(False)
      println("  " ++ me ++ ": resume(False) returned " ++ f.show ++ "; I return " ++ (t + f).show)
      t + f
  action()

fun example-trace() : console ()
  println("6. tracing resume twice")
  val r = count-true-traced
    println("action: start")
    val a = flip()
    println("    action: a = " ++ a.show ++ ", calling 2nd flip")
    val b = flip()
    println("      action: a = " ++ a.show ++ ", b = " ++ b.show)
    a || b
  println("result = " ++ r.show)

// ---------------------------------------------------------------------
// main
// ---------------------------------------------------------------------

fun main()
  example-once()
  example-return()
  example-zero()
  example-twice()
  example-trace()
