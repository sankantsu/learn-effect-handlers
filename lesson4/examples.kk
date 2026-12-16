// =====================================================================
// Lesson 4: State, built from a handler
//
// Run me:   ./run lesson4/examples
//
// Mutable state is usually a built-in language feature. With effect
// handlers it's just another effect: two operations, `get` and `set`,
// and a handler that decides where the value lives.
//
// This lesson shows two such handlers:
//   - one that keeps the value in a `var` (like lesson 2), and
//   - one with NO mutable variable at all: the state is passed along
//     through `resume`.
// =====================================================================

// ---------------------------------------------------------------------
// 1. An effect with a type parameter
//
// `state<s>` works for any state type s: state<int>, state<string>, ...
// ---------------------------------------------------------------------

effect state<s>
  fun get() : s
  fun set(x : s) : ()

// Helper built from the two operations -- an ordinary function.
fun modify(f : s -> s) : state<s> ()
  set(f(get()))

// A program that uses state<int>. It knows nothing about where the
// state is stored.
fun count-down() : <state<int>,console,div> ()
  val n = get()
  if n > 0 then
    println("  n = " ++ n.show)
    set(n - 1)
    count-down()

// ---------------------------------------------------------------------
// 2. Handler #1: keep the value in a var
// ---------------------------------------------------------------------

fun with-state(init : s, action : () -> <state<s>|e> a) : e a
  var current := init
  with handler
    fun get()  current
    fun set(x) current := x
  action()

fun example-var() : <console,div> ()
  println("2. state in a var")
  with-state(3, count-down)

  val r = with-state("hello")
    modify(fn(s) s ++ ", world")
    modify(fn(s) s ++ "!")
    get()
  println("  " ++ r)

// ---------------------------------------------------------------------
// 3. Handler #2: no var -- pass the value along through `resume`
//
// We show the idea on a simpler effect first: `tick()` adds one to a
// hidden counter, and the handler reports the final count.
//
// The trick: the handler doesn't return a plain result. It returns a
// FUNCTION that is waiting for the current count:
//
//   "given the current count n, run the rest of the computation"
//
// Read the two clauses with that in mind:
//
//   return(x)  fn(n) (x, n)
//       The computation finished with x. Given the count n,
//       the answer is (x, n).
//
//   ctl tick() fn(n) resume(())(n + 1)
//       Given the count n: resume the rest of the computation.
//       By lesson 3's rule, resume(()) returns the HANDLER's result
//       type, which is again "a function waiting for the count".
//       So give it the new count, n + 1.
//
// Finally, the handled block as a whole is such a function too
// (ticks-fn below). Calling it with the initial count, 0, is what
// starts the counting (count-ticks below).
// ---------------------------------------------------------------------

effect counter
  ctl tick() : ()

// Step 1: the handler. Its result type is a FUNCTION  int -> e (a, int).
fun ticks-fn(action : () -> <counter|e> a) : e (int -> e (a, int))
  with handler
    return(x)  fn(n) (x, n)
    ctl tick() fn(n) resume(())(n + 1)
  action()

// Step 2: call that function with the initial count.
fun count-ticks(action : () -> <counter|e> a) : e (a, int)
  ticks-fn(action)(0)

// Koka detail (see lesson 5, section 4): `ctl tick()` returns a lambda
// and calls resume only LATER, after the clause has returned. Results
// are correct, but Koka's automatic `finally` cleanup assumes a `ctl`
// clause that returns without resuming has abandoned the computation.
// For "resume later", `raw ctl` is the precise tool.

fun example-ticks() : console ()
  println("3. passing the count through resume")
  val r = count-ticks
    tick()
    tick()
    tick()
    "done"
  println("  " ++ r.show)

// Trace of  count-ticks { tick(); tick(); "done" }:
//
//   ticks-fn(action)     action performs tick()       -> clause #1
//                        clause #1 returns  F1 = fn(n) resume1(())(n + 1)
//   F1(0)                calls resume1(()) ... which continues the action,
//                        which performs tick() again   -> clause #2
//                        resume1(()) returns F2 = fn(n) resume2(())(n + 1)
//      F2(0 + 1)         calls resume2(()) ... the action finishes "done"
//                        resume2(()) returns  F3 = fn(n) ("done", n)
//         F3(1 + 1)      = ("done", 2)
//
// The count never lives in a variable: it is an ARGUMENT, handed from
// one step of the computation to the next.

// ---------------------------------------------------------------------
// 3b. Tracing count-ticks
//
// Same handler as ticks-fn, with prints. Watch for:
//   - the tick clause does NOT call resume when it is entered. It only
//     returns a function, and the action stays suspended until that
//     function is called with a count;
//   - each F(n) calls resume(()), which continues the action up to its
//     NEXT tick (or its end) and hands back the next function.
// (The action returns a string here, so the trace can print it.)
// ---------------------------------------------------------------------

fun ticks-fn-traced(action : () -> <counter,console> string) : console (int -> console (string, int))
  with handler
    return(x : string)
      println("    return clause: returning F_end, waiting for the count")
      fn(n : int)
        println("    F_end(" ++ n.show ++ ") = (" ++ x.show ++ ", " ++ n.show ++ ")")
        (x, n)
    ctl tick()
      println("    tick clause: returning a function F, waiting for the count (no resume yet)")
      fn(n : int)
        println("  F(" ++ n.show ++ "): calling resume(())")
        val next = resume(())
        println("  F(" ++ n.show ++ "): resume(()) returned a function; calling it with " ++ (n + 1).show)
        val result = next(n + 1)
        println("  F(" ++ n.show ++ "): next() returned a value " ++ result.show ++ "; returning it")
        result
  action()

fun count-ticks-traced(action : () -> <counter,console> string) : console (string, int)
  val f = ticks-fn-traced(action)
  println("count-ticks: ticks-fn returned a function; calling it with 0")
  f(0)

fun example-ticks-traced() : console ()
  println("3b. tracing count-ticks")
  val r = count-ticks-traced
    println("action: start, tick #1")
    tick()
    println("action: tick #2")
    tick()
    println("action: finished")
    "done"
  println("result = " ++ r.show)

// ---------------------------------------------------------------------
// 4. Why care?
//
//   - Nothing is mutable, yet the program reads like imperative code.
//     This is exactly the state monad  s -> (a, s)  of Haskell -- but
//     the program doesn't need to be written in monadic style.
//   - It explains what mutable state IS: "the rest of the computation,
//     waiting to be told the current value".
//   - Koka's own `var` is implemented as an effect handler, too (the
//     `local` effect you may have seen in error messages).
// ---------------------------------------------------------------------

fun main()
  example-var()
  example-ticks()
  example-ticks-traced()
