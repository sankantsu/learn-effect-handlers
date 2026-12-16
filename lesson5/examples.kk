// =====================================================================
// Lesson 5: Generators
//
// Run me:   ./run lesson5/examples
//
// A generator is a computation that produces values one at a time:
// it `yield`s a value, pauses, and continues when asked for the next.
//
// With handlers, `yield` is just an operation. The handler decides
// what happens to each value -- and, by holding on to `resume`, WHEN
// the generator continues. Compare your interpreter's stage 4.
// =====================================================================

effect yield<a>
  ctl yield(x : a) : ()

// ---------------------------------------------------------------------
// 1. Producers
//
// A producer is any function that calls yield. It doesn't build a list,
// and doesn't know who consumes the values, or how many they want.
// ---------------------------------------------------------------------

fun count-up(n : int) : <yield<int>,div> ()
  for(0, n - 1) fn(i)
    yield(i)

// Generators made by handlers are STACKFUL: yield can be called from
// any depth of nested calls -- here, from inside a recursive traversal.
// (Python only allows yield directly in the generator's own body; your
// stage 4 generators were stackful, like these.)
type tree
  Leaf(value : int)
  Node(left : tree, right : tree)

fun leaves(t : tree) : yield<int> ()
  match t
    Leaf(v)    -> yield(v)
    Node(l, r) ->
      leaves(l)
      leaves(r)

val example-tree = Node(Node(Leaf(1), Leaf(2)), Node(Leaf(3), Node(Leaf(4), Leaf(5))))

// ---------------------------------------------------------------------
// 2. Push-style consumers: the handler is called for each value
//
// "Push": the producer drives; each yield pushes a value into the
// handler. These are like a `for` loop over the generator.
// ---------------------------------------------------------------------

// Run `f` on every yielded value: resume once, right away.
fun for-each-gen(action : () -> <yield<a>|e> (), f : a -> e ()) : e ()
  with handler
    fun yield(x) f(x)
  action()

// Take the first k values, then STOP the producer: don't resume.
// (Early exit is just "resume zero times", as in lesson 3.)
fun take-push(k : int, action : () -> <yield<a>|e> ()) : e list<a>
  var acc  := []
  var left := k
  with handler
    return(_) acc.reverse                 // producer ran out
    ctl yield(x)
      acc  := Cons(x, acc)
      left := left - 1
      if left <= 0 then acc.reverse       // enough: abandon the rest
      else resume(())
  action()

fun example-push() : <console,div> ()
  println("2. push-style consumers")
  for-each-gen({ leaves(example-tree) }) fn(x)
    println("  leaf " ++ x.show)
  // count-up(1000000) would run a long time -- but take-push stops it:
  println("  take-push(3, count-up(1000000)) = " ++ take-push(3, { count-up(1000000) }).show)

// ---------------------------------------------------------------------
// 3. Pull-style: the CONSUMER asks for the next value
//
// Push-style can't do everything. Try comparing two generators element
// by element: each consumer handler drives ONE producer, and there is
// no way to step two of them in lockstep.
//
// Solution: turn the generator into a value the consumer can hold, and
// advance it whenever it wants. That's your stage 4 `next`.
//
// A step is either Done, or a yielded value plus "how to continue":
//
//   step<a, e>  -- `e` is the effect of continuing the producer.
//                  `e :: E` declares e as an EFFECT type parameter.
// ---------------------------------------------------------------------

type step<a, e :: E>
  Done
  Yielded(value : a, next : () -> e step<a, e>)

// The handler: on yield, DON'T resume now. Return the value together
// with a function that resumes later -- exactly your stage 4 code:
//
//     gen.on_next = lambda: k(v)        # save the continuation
//     return gen.caller_k(v)            # hand v to the `next` caller
//
// Note `raw ctl` instead of `ctl` -- section 4 explains why.
fun to-step(action : () -> <yield<a>|e> ()) : e step<a, e>
  with handler
    return(_) Done
    raw ctl yield(x) Yielded(x, fn() rcontext.resume(()))
  action()

// `rcontext` is what a `raw ctl` clause gets instead of `resume`.
// rcontext.resume(v) is the same as resume(v).
//
// Where does `next()` return to? In your interpreter, `next` had to
// set `gen.caller_k = k` each time, so that the generator's NEXT yield
// would return to the right place. Here that is automatic: by lesson
// 3's rule, the value of resume(...) is the clause's result for the
// next yield (or Done) -- so each next() returns the next step.

// Type note: calling next() performs the producer's effects, and the
// recursion isn't structural (next() is not a sub-term of s), so the
// step's effect row and this function's must be the same: <console,div|e>.
fun print-steps(s : step<int, <console,div|e>>) : <console,div|e> ()
  match s
    Done -> println("  Done")
    Yielded(x, next) ->
      println("  got " ++ x.show ++ ", asking for next")
      print-steps(next())

fun example-pull() : <console,div> ()
  println("3. pull-style")
  print-steps(to-step { count-up(3) })

// ---------------------------------------------------------------------
// 4. Why `raw ctl`? -- `finally`, and when cleanup runs
//
// `with finally { ... }` runs cleanup code when a computation ends,
// whether it finishes normally or is abandoned (like try/finally).
//
// To make that work, Koka watches every `ctl` clause: if the clause
// RETURNS WITHOUT HAVING CALLED resume, Koka assumes the rest of the
// computation is abandoned, and runs its `finally` code right then.
//
// That's right for exceptions and take-push (resume is never called).
// It's WRONG when resume is saved and called later: cleanup would run
// at every yield, while the generator is still alive.
//
// `raw ctl` turns that automatic cleanup off. In exchange, cleaning up
// is now your job: rcontext.finalize(r) runs the suspended
// computation's `finally` code (r is just a result value to return).
// ---------------------------------------------------------------------

fun to-step-ctl(action : () -> <yield<a>|e> ()) : e step<a, e>
  with handler
    return(_) Done
    ctl yield(x) Yielded(x, fn() resume(()))    // ctl: the wrong tool
  action()

fun noisy-count(n : int) : <yield<int>,console,div> ()
  with finally { println("  [cleanup]") }
  count-up(n)

fun example-finally() : <console,div> ()
  println("4. finally")
  println(" push, take 2 (abandoned after 2):")
  println("  " ++ take-push(2, { noisy-count(5) }).show)
  println(" pull with ctl (WRONG: cleanup at every yield):")
  print-steps(to-step-ctl { noisy-count(2) })
  println(" pull with raw ctl (cleanup once, at the end):")
  print-steps(to-step { noisy-count(2) })

// Lesson 4 note: run-state-pure also returned `fn(st) resume(...)` from
// a `ctl` clause -- calling resume AFTER the clause returned. Results
// are correct, but a `finally` inside the action would fire at every
// get/set. `raw ctl` is the precise tool there too.

fun main()
  example-push()
  example-pull()
  example-finally()
