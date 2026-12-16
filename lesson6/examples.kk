// =====================================================================
// Lesson 6: Continuations as data -- search strategies and threads
//
// Run me:   ./run lesson6/examples
//
// In lesson 3, the handler for flip resumed twice, one branch after the
// other: that is depth-first search, and the order is baked into the
// handler. In lesson 5, a handler stored ONE resume in a data structure
// (a step) and let a consumer decide when to continue.
//
// This lesson combines the two: store MANY continuations, and pick
// which one to run next. A queue of them gives breadth-first search;
// the same queue gives a round-robin thread scheduler.
// =====================================================================

effect nondet
  ctl flip() : bool
  ctl dead-end() : a

effect state<s>
  fun get() : s
  fun set(x : s) : ()

fun all-results(action : () -> <nondet|e> a) : e list<a>
  with handler
    return(x)     [x]
    ctl flip()    resume(True) ++ resume(False)
    ctl dead-end() []
  action()

fun with-state(init : s, action : () -> <state<s>|e> a) : e a
  var current := init
  with handler
    fun get()  current
    fun set(x) current := x
  action()

// ---------------------------------------------------------------------
// 1. Warm-up: multi-shot meets state
//
// What happens to state when a continuation is resumed twice? It
// depends on which handler is outside -- the lesson 4 question again,
// but now with branches instead of failure.
// ---------------------------------------------------------------------

fun prog() : <nondet,state<int>> int
  val _ = flip()
  set(get() + 1)
  get()

fun example-order() : console ()
  println("1. state and nondeterminism")

  // State OUTSIDE: one counter, shared by both branches. The second
  // branch sees the first branch's increment.
  val shared = with-state(0) { all-results(prog) }
  println("  state outside: " ++ shared.show)        // [1,2]

  // State INSIDE: the state handler (and its var!) is part of the
  // continuation that flip captured. Each resume starts with the var
  // as it was when flip was called, so each branch starts from 0 --
  // backtracking for free.
  val separate = all-results { with-state(0, prog) }
  println("  state inside:  " ++ separate.show)      // [1,1]

// Note: how? There is ONE var, but when an operation's continuation is
// captured through the var's scope, Koka saves the var's value at that
// moment, and every resume first writes the saved value back
// (prompt-local-var in std/core/hnd.kk). So a var behaves exactly like
// the pure state-passing handler of lesson 4.
// Not every language does this: OCaml 5 continuations are one-shot,
// and a mutable ref would simply be shared by all branches.

// ---------------------------------------------------------------------
// 1b. The same "state inside" run, traced
//
// Handler nesting (outermost first):
//
//   all-results          <- handles flip
//     with-state(0)      <- handles get/set; its var is created here
//       prog
//
// flip is not handled by with-state, so it goes to all-results. The
// continuation `resume` captured there is "the rest of prog, INSIDE
// with-state" -- so it includes with-state's handler and its var.
// ---------------------------------------------------------------------

fun prog-traced() : <nondet,state<int>,console> int
  println("      prog: flip()")
  val b = flip()
  println("      prog: flip() returned " ++ b.show)
  val n : int = get()
  set(n + 1)
  val r : int = get()
  println("      prog: return " ++ r.show)
  r

fun all-results-traced(action : () -> <nondet,console|e> a) : <console|e> list<a>
  with handler
    return(x)
      println("  all-results: return clause, wrap in a list")
      [x]
    ctl flip()
      println("  all-results: flip -> resume(True)")
      val xs = resume(True)
      println("  all-results: True branch gave a list of " ++ xs.length.show ++ "; resume(False)")
      val ys = resume(False)
      println("  all-results: False branch gave a list of " ++ ys.length.show ++ "; append")
      xs ++ ys
    ctl dead-end() []
  action()

fun with-state-traced(init : int, action : () -> <state<int>,console|e> a) : <console|e> a
  println("    with-state: create var current := " ++ init.show)
  var current := init
  with handler
    return(x)
      println("    with-state: return clause, current == " ++ current.show)
      x
    fun get()
      println("    with-state: get() -> " ++ current.show)
      current
    fun set(x : int)
      println("    with-state: set(" ++ x.show ++ ")")
      current := x
  action()

fun example-order-traced() : console ()
  println("1b. state inside, traced")
  val r : list<int> = all-results-traced { with-state-traced(0, prog-traced) }
  println("  result: " ++ r.show)

// ---------------------------------------------------------------------
// 2. When depth-first search gets stuck
//
// `nat()` chooses ANY natural number: 0, or else 1 + another nat.
// The tree of choices is infinite:
//
//          flip
//         /    \
//        0     flip
//             /    \
//            1     flip
//                 /    \
//                2     ...
//
// Depth-first search runs the True branch first, then the False
// branch. With ONE nat, that works: 0, 1, 2, ... (lazily, forever).
// With TWO, DFS fixes x = 0 and then tries y = 0, 1, 2, ... forever:
// it never gets to x = 1.
//
//   all-results { val x = nat(); val y = nat(); ... }   // never ends
//
// Even `all-results { nat() }` never ends -- not because it's stuck,
// but because it tries to build an infinite list. And a guard doesn't
// help: `if n < 5 then n else dead-end()` still explores every n.
// (Try it if you like -- then press Ctrl-C.)
// ---------------------------------------------------------------------

fun nat-ex() : <nondet,div> int
  if flip() then 0 else 1 + nat-ex()

// ---------------------------------------------------------------------
// 3. Turning the search into a data structure
//
// As in lesson 5, use raw ctl to store continuations instead of running
// them. A flip becomes a Choice node holding BOTH continuations -- the
// same rcontext is resumed twice, once from each lambda.
//
// The handler only builds the tree lazily. Nothing runs until someone
// calls `left()` or `right()`; the consumer chooses the order.
// ---------------------------------------------------------------------

type tree<a, e :: E>
  Leaf(value : a)
  Fail
  Choice(left : () -> e tree<a, e>, right : () -> e tree<a, e>)

fun to-tree(action : () -> <nondet|e> a) : e tree<a, e>
  with handler
    return(x)      Leaf(x)
    raw ctl flip() Choice(fn() rcontext.resume(True), fn() rcontext.resume(False))
    ctl dead-end() Fail
  action()

// Depth-first, now written as a consumer: plain recursion over the tree.
// (The recursion uses Koka's call stack as the to-do list.)
fun dfs-all(t : tree<a, <div|e>>) : <div|e> list<a>
  match t
    Leaf(x)      -> [x]
    Fail         -> []
    Choice(l, r) -> dfs-all(l()) ++ dfs-all(r())

fun example-tree() : <console,div> ()
  println("3. search as a tree")
  val t = to-tree
    if flip() then
      if flip() then "a" else "b"
    else
      if flip() then dead-end() else "c"
  println("  dfs-all: " ++ dfs-all(t).show)          // ["a","b","c"]

// Breadth-first search needs an explicit to-do list: a QUEUE of
// subtrees not explored yet. Take one from the front; if it is a
// Choice, put both children at the BACK. Shallow nodes are visited
// before deeper ones, so an infinite branch can't block the others.
//
//   queue: [root]
//     root is Choice(l, r)       -> queue: [l, r]
//     l    is Choice(l1, r1)     -> queue: [r, l1, r1]
//     r    is Leaf("c")          -> output "c"; queue: [l1, r1]
//     ...
//
// Writing it is exercise 6.3.

// ---------------------------------------------------------------------
// 4. The same idea for threads
//
// A thread that calls `pause()` gives up control. The handler stores
// the rest of the thread (its continuation) as data, just like a
// Choice node, but with one continuation instead of two.
//
// A scheduler keeps a queue of paused threads and runs them in turn.
// That is cooperative multitasking -- and exactly how OCaml 5's
// effect-based concurrency libraries (e.g. Eio) are built.
// ---------------------------------------------------------------------

effect pause
  ctl pause() : ()

type thread<e :: E>
  Finished
  Paused(rest : () -> e thread<e>)

// Run a thread until it pauses or finishes.
fun spawn-ex(action : () -> <pause|e> ()) : e thread<e>
  with handler
    return(_)       Finished
    raw ctl pause() Paused(fn() rcontext.resume(()))
  action()

// Run ONE thread to completion, one slice at a time.
fun run-alone(t : thread<<console,div|e>>) : <console,div|e> ()
  match t
    Finished  -> println("  (finished)")
    Paused(k) ->
      println("  (paused)")
      run-alone(k())

fun example-thread() : <console,div> ()
  println("4. a thread, one slice at a time")
  val t = spawn-ex
    println("  hello")
    pause()
    println("  world")
  run-alone(t)
  // With two threads and a queue you get interleaving: exercise 6.6.

fun main()
  example-order()
  example-order-traced()
  example-tree()
  example-thread()
