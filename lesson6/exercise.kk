// =====================================================================
// Lesson 6 exercises
//
// Stubs compile but give wrong answers. Replace the parts marked TODO.
// Don't change the signatures.
//
// Check your work:   ./run lesson6/test
// =====================================================================
module lesson6/exercise

pub effect nondet
  ctl flip() : bool
  ctl dead-end() : a

pub effect state<s>
  fun get() : s
  fun set(x : s) : ()

// Given: depth-first search, collecting every result.
pub fun all-results(action : () -> <nondet|e> a) : e list<a>
  with handler
    return(x)      [x]
    ctl flip()     resume(True) ++ resume(False)
    ctl dead-end() []
  action()

// Given: state, returning the result AND the final state.
pub fun run-state(init : s, action : () -> <state<s>|e> a) : e (a, s)
  var current := init
  with handler
    return(x)  (x, current)
    fun get()  current
    fun set(x) current := x
  action()

// Given: the search tree and the handler that builds it (examples, 3).
pub type tree<a, e :: E>
  Leaf(value : a)
  Fail
  Choice(left : () -> e tree<a, e>, right : () -> e tree<a, e>)

pub fun to-tree(action : () -> <nondet|e> a) : e tree<a, e>
  with handler
    return(x)      Leaf(x)
    raw ctl flip() Choice(fn() rcontext.resume(True), fn() rcontext.resume(False))
    ctl dead-end() Fail
  action()

// ---------------------------------------------------------------------
// Exercise 6.1 / 6.2: the same program, two handler orders
//
// Use all-results and run-state; the only question is which is outside.
//
// 6.1 explore-shared: ONE counter for the whole search, starting at 0.
//     Return every result, and the counter's value after the whole
//     search has finished.
//
// 6.2 explore-separate: each branch has its OWN counter, starting at 0.
//     Return, for every branch, its result and its own final counter.
//
// For a program that adds 1 before each flip and 1 at the end:
//   explore-shared   == ([...4 results...], 7)   -- 1 + 2 + 4 increments
//   explore-separate == [(r1, 3), (r2, 3), (r3, 3), (r4, 3)]
// ---------------------------------------------------------------------
pub fun explore-shared(action : () -> <nondet,state<int>|e> a) : e (list<a>, int)
  ([], 0)  // TODO

pub fun explore-separate(action : () -> <nondet,state<int>|e> a) : e list<(a, int)>
  []  // TODO

// ---------------------------------------------------------------------
// Exercise 6.3: breadth-first search
//
// Return the first n results of the tree in breadth-first order
// (fewer if the tree has fewer). Keep a queue of unexplored subtrees,
// as in the examples (section 3):
//   - take the first one and force it;
//   - Leaf: that's a result.  Fail: skip it.
//   - Choice(l, r): add l, THEN r, to the BACK of the queue.
// Stop as soon as you have n results: the tree may be infinite.
// (If the tests hang in 6.4 or 6.5, your search is probably depth-first.)
//
// A list works fine as a queue: `rest ++ [l, r]` adds to the back.
//
//   bfs-take(3, to-tree { if flip() then (if flip() then 1 else 2) else 3 })
//     == [3, 1, 2]      (3 is at depth 1; 1 and 2 at depth 2)
// ---------------------------------------------------------------------
pub fun bfs-take(n : int, t : tree<a, <div|e>>) : <div|e> list<a>
  []  // TODO

// ---------------------------------------------------------------------
// Exercise 6.4: choose any natural number
//
// nat() returns 0, 1, 2, ... -- one choice per branch. Use flip.
//
//   bfs-take(4, to-tree { nat() }) == [0, 1, 2, 3]
// ---------------------------------------------------------------------
pub fun nat() : <nondet,div> int
  0  // TODO

// ---------------------------------------------------------------------
// Exercise 6.5: an unbounded search
//
// Find natural numbers x <= y with x + y == sum and x * y == product.
// Choose x and y with nat(), rule out the rest with dead-end(), and
// let bfs-take find the first solution. (With depth-first search this
// would never finish: see the examples, section 2.)
//
// Only call this when a solution exists: otherwise BFS searches forever.
//
//   find-pair(7, 12) == (3, 4)
// ---------------------------------------------------------------------
pub fun find-pair(sum : int, product : int) : div (int, int)
  (0, 0)  // TODO

// ---------------------------------------------------------------------
// Exercise 6.6: a round-robin scheduler
//
// spawn: run a thread until it pauses or finishes, as in the examples
//        (section 4). Use raw ctl.
//
// round-robin: run all threads, interleaved. Keep a queue: take the
//        first, run it one slice; if it paused, put the rest at the
//        BACK. Stop when the queue is empty.
//
//   Hint: what goes in the queue? Something you can call to run the
//   next slice: `() -> <div|e> thread<<div|e>>`. A paused thread's
//   `rest` is one; for a thread that hasn't started, `fn() spawn(t)`.
//
// With t1 = { say("a1"); pause(); say("a2") }
//      t2 = { say("b1"); pause(); say("b2"); pause(); say("b3") }
// round-robin([t1, t2]) says a1, b1, a2, b2, b3.
// ---------------------------------------------------------------------

pub effect pause
  ctl pause() : ()

pub type thread<e :: E>
  Finished
  Paused(rest : () -> e thread<e>)

pub fun spawn(action : () -> <pause|e> ()) : e thread<e>
  Finished  // TODO

pub fun round-robin(threads : list<() -> <pause,div|e> ()>) : <div|e> ()
  ()  // TODO
