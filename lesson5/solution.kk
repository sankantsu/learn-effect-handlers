// =====================================================================
// Lesson 5 exercises: my solutions
//
// The problems, with stubs, are in exercise.kk.
//
// Check them:   ./run --solution lesson5/test
// =====================================================================
module lesson5/solution

pub effect yield<a>
  ctl yield(x : a) : ()

// Given: a simple producer.
pub fun count-up(n : int) : <yield<int>,div> ()
  for(0, n - 1) fn(i)
    yield(i)

// A binary tree with values in the nodes (e.g. a binary search tree).
pub type btree
  Empty
  Branch(left : btree, value : int, right : btree)

// Like the examples' step, plus `close`: abandon the generator and run
// its cleanup (`finally`) code.
pub type step<a, e :: E>
  Done
  Yielded(value : a, next : () -> e step<a, e>, close : () -> e ())

// ---------------------------------------------------------------------
// Exercise 5.1 (push consumer): collect everything
//
//   gen-to-list { count-up(3) }   == [0, 1, 2]
// ---------------------------------------------------------------------
pub fun gen-to-list(action : () -> <yield<a>|e> ()) : e list<a>
  var res := []
  with handler
    return (_) res
    fun yield(x) res := res ++ [x]
  action()

// ---------------------------------------------------------------------
// Exercise 5.2 (producer): in-order traversal
//
// Yield the values of the tree in order: left subtree, then the node's
// value, then the right subtree.
//
//   gen-to-list { inorder(Branch(Branch(Empty, 1, Empty), 2, Empty)) }
//     == [1, 2]
// ---------------------------------------------------------------------
pub fun inorder(t : btree) : yield<int> ()
  match t
    Empty -> ()
    Branch(left, v, right) ->
      inorder(left)
      yield(v)
      inorder(right)

// ---------------------------------------------------------------------
// Exercise 5.3 (push consumer with early exit): first match
//
// Return the first yielded value that satisfies `pred`, or Nothing if
// the producer finishes without one. Stop the producer as soon as you
// have found it: it must not produce any more values.
//
//   first-where(fn(x) x > 2, { count-up(1000000) })   == Just(3)
// ---------------------------------------------------------------------
pub fun first-where(pred : a -> e bool, action : () -> <yield<a>|e> ()) : e maybe<a>
  with handler
    return(x) -> Nothing
    ctl yield(x)
      if pred(x) then
        Just(x)
      else
        resume(())
  action()

// ---------------------------------------------------------------------
// Exercise 5.4 (handler): a pull-style generator with close
//
// Like `to-step` in the examples, but each Yielded also carries a
// `close` function. Use `raw ctl` (examples, section 4):
//   - next:  rcontext.resume(())
//   - close: rcontext.finalize(Done) -- runs the suspended producer's
//            `finally` code. It returns a step, which you can ignore:
//              fn() { val _ = rcontext.finalize(Done); () }
//
// The tests check that:
//   - creating the step runs the producer only up to its first yield;
//   - cleanup runs when close() is called -- and NOT before.
// ---------------------------------------------------------------------
pub fun to-step(action : () -> <yield<a>|e> ()) : e step<a, e>
  with handler
    return(_) Done
    raw ctl yield(x)
      Yielded(
        x,
        fn() rcontext.resume(()),
        fn() { val _ = rcontext.finalize(Done); () }
      )
  action()

// ---------------------------------------------------------------------
// Exercise 5.5 (pull consumer): compare two generators in lockstep
//
// same-elements: True if both steps produce exactly the same values in
// the same order (and the same number of them). Advance both together
// and stop at the first difference -- don't ask either producer for
// more than needed.
//
// same-inorder: True if two trees have the same in-order values, even
// if their shapes differ. Use same-elements, to-step and inorder.
// This is the classic "same fringe" problem: with generators it needs
// no intermediate lists, and stops at the first difference.
// ---------------------------------------------------------------------
pub fun same-elements(s1 : step<int, <div|e>>, s2 : step<int, <div|e>>) : <div|e> bool
  // match s1
  //   Done ->
  //     match s2
  //       Done -> True
  //       y -> False
  //   Yielded(x1, next1, _) ->
  //     match s2
  //       Done -> False
  //       Yielded(x2, next2, _) ->
  //         if x1 == x2 then
  //           val ss1 = next1()
  //           val ss2 = next2()
  //           same-elements(ss1, ss2)
  //         else
  //           False
  match (s1, s2)
    (Done, Done) -> True
    (Yielded(x1, next1, _), Yielded(x2, next2, _)) | x1 == x2 ->
      same-elements(next1(), next2())
    _ -> False

pub fun same-inorder(t1 : btree, t2 : btree) : div bool
  val s1 = to-step { inorder(t1) }
  val s2 = to-step { inorder(t2) }
  same-elements(s1, s2)

// ---------------------------------------------------------------------
// Exercise 5.6 (pull consumer): take with cleanup
//
// Return the first k values of the step (fewer if it is Done sooner).
// If you stop while the generator is still suspended (a Yielded you
// won't continue), close it -- so its cleanup runs exactly once.
//
//   take-steps(2, to-step { count-up(5) })   == [0, 1]
// ---------------------------------------------------------------------
pub fun take-steps(k : int, s : step<a, <div|e>>) : <div|e> list<a>
  match s
    Done -> []
    Yielded(x, next, close) ->
      if k <= 0 then
        close()
        []
      else
        Cons(x, take-steps(k - 1, next()))
