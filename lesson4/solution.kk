// =====================================================================
// Lesson 4 exercises: my solutions
//
// The problems, with stubs, are in exercise.kk.
//
// Check them:   ./run --solution lesson4/test
// =====================================================================
module lesson4/solution

// The operations are declared with `ctl`, so a handler may use either
// `fun` clauses (4.1) or `ctl` clauses with resume (4.3).
// (Handling a `fun`-declared operation with `ctl` only gives a warning,
// but declaring them as `ctl` says what we mean.)
pub effect state<s>
  ctl get() : s
  ctl set(x : s) : ()

pub effect failure
  ctl fail(msg : string) : a

// Given (from lesson 3).
pub fun to-either(action : () -> <failure|e> a) : e either<string, a>
  with handler
    return(x)     Right(x)
    ctl fail(msg) Left(msg)
  action()

// ---------------------------------------------------------------------
// Exercise 4.1 (handler): state in a var, reporting the final state
//
// Run `action` with the state starting at `init`. Return the action's
// result together with the FINAL state.
//
//   run-state(5) { set(get() * 2); "ok" }   == ("ok", 10)
// ---------------------------------------------------------------------
pub fun run-state(init : s, action : () -> <state<s>|e> a) : e (a, s)
  var cur := init
  with handler
    fun get() cur
    fun set(x) cur := x
  val r = action()
  (r, cur)

// ---------------------------------------------------------------------
// Exercise 4.2 (program): number the elements
//
// Pair each element with a number taken from the state: the first
// element gets the current state n, the next one n + 1, and so on.
// Leave the state at the next unused number.
//
//   run-state(10) { number-list(["a", "b"]) }
//     == ([(10, "a"), (11, "b")], 12)
// ---------------------------------------------------------------------
pub fun number-list(xs : list<a>) : state<int> list<(int, a)>
  match xs
    Nil -> []
    Cons(x, tail) ->
      val cur = get()
      val y = (cur, x)
      set(cur + 1)
      Cons(y, number-list(tail))

// ---------------------------------------------------------------------
// Exercise 4.3 (handler): state WITHOUT a var
//
// Same behaviour as run-state, but with no `var` (and no other mutable
// variable): pass the state along through `resume`, like `count-ticks`
// in the examples.
//
// Suggested structure (as in the examples):
//   - a helper handler whose result type is a function
//       s -> e (a, s)       "given the current state, finish the run"
//   - run-state-pure calls that function with `init`.
//
// Replace the whole stub body; add the helper above it.
// The tests can't see whether you used a var -- that's on your honour!
// ---------------------------------------------------------------------

fun run-state-fn(action : () -> <state<s>|e> a) : e (s -> e (a, s))
  with handler
    return (x) fn(st) (x, st)
    ctl get() fn(st) resume(st)(st)
    ctl set(x) fn(st) resume(())(x)
  action()

pub fun run-state-pure(init : s, action : () -> <state<s>|e> a) : e (a, s)
  run-state-fn(action)(init)

// ---------------------------------------------------------------------
// Exercise 4.4 (program): withdrawals that may fail
//
// The state is a bank balance. For each amount in order:
//   - if amount > balance:  fail("insufficient funds: need A, have B")
//                           (A = amount, B = current balance)
//   - otherwise:            subtract it from the balance.
//
//   run-state(100) { to-either { withdraw-all([30, 50]) } }
//     == (Right(()), 20)
// ---------------------------------------------------------------------
pub fun withdraw-all(amounts : list<int>) : <state<int>,failure> ()
  match amounts
    Nil -> ()
    Cons(x, tail) ->
      val balance = get()
      if x > balance then
        fail("insufficient funds: need " ++ x.show ++ ", have " ++ balance.show)
      else
        set(balance - x)
        withdraw-all(tail)

// ---------------------------------------------------------------------
// Exercise 4.5 (composing handlers): what happens to the state on failure?
//
// Write each function as ONE combination of run-state and to-either
// around withdraw-all(amounts). They differ only in the ORDER of the
// two handlers.
//
// Before you run the tests, predict for  init = 70, amounts = [30, 50]
// (30 succeeds, 50 fails):
//   - keep-on-failure:     is the balance after the failure 70 or 40?
//   - rollback-on-failure: is there a balance in the result at all?
// The result TYPES are a big hint.
// ---------------------------------------------------------------------

// The failure is reported, AND the balance at the moment of failure
// is returned.
pub fun keep-on-failure(init : int, amounts : list<int>) : (either<string, ()>, int)
  with run-state(init)
  with to-either
  withdraw-all(amounts)

// On failure there is no balance in the result at all: the whole
// transaction is gone.
pub fun rollback-on-failure(init : int, amounts : list<int>) : either<string, ((), int)>
  with to-either
  with run-state(init)
  withdraw-all(amounts)
