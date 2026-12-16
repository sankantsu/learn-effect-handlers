// =====================================================================
// Lesson 2 exercises: my solutions
//
// The problems, with stubs, are in exercise.kk.
//
// The effects are declared for you below. Your job: write handlers
// (2.1, 2.4, 2.5) and effectful programs (2.2, 2.3).
//
// Check them:   ./run --solution lesson2/test
// =====================================================================
module lesson2/solution

pub effect ask
  fun ask() : int

pub effect emit
  fun emit(msg : string) : ()

// ---------------------------------------------------------------------
// Exercise 2.1 (handler): answer asks from a list
//
// Answer successive ask() calls with the elements of `xs`, in order.
// Once `xs` is used up, answer 0.
//
//   ask-from-list([5, 6]) { [ask(), ask(), ask()] }  ==  [5, 6, 0]
//
// Hint: keep the remaining list in a `var`.
// ---------------------------------------------------------------------
pub fun ask-from-list(xs : list<int>, action : () -> <ask|e> a) : e a
  var rest := xs
  with handler
    fun ask()
      match rest
        Nil -> 0
        Cons(x, tail) ->
          rest := tail
          x
  action()

// ---------------------------------------------------------------------
// Exercise 2.2 (program): ask k times
//
// Call ask() k times and return the answers in order.
//
//   ask-from-list([1, 2, 3]) { ask-many(2) }  ==  [1, 2]
//
// Note the type: this function only USES ask; it doesn't know or care
// who answers. (`div`, because recursion on an int isn't structural.)
// ---------------------------------------------------------------------
pub fun ask-many(k : int) : <ask,div> list<int>
  // if k <= 0 then
  //   []
  // else
  //   Cons(ask(), ask-many(k - 1))
  var ans := []
  repeat (k)
    ans := Cons(ask(), ans)
  ans.reverse

// ---------------------------------------------------------------------
// Exercise 2.3 (program): sum until zero
//
// Keep calling ask() and summing the answers. Stop as soon as an answer
// is 0, and return the sum. Don't ask again after you see the 0.
//
//   ask-from-list([3, 4, 5]) { sum-until-zero() }  ==  12
// ---------------------------------------------------------------------
pub fun sum-until-zero() : <ask,div> int
  val x = ask()
  if x == 0 then
    0
  else
    x + sum-until-zero()

// ---------------------------------------------------------------------
// Exercise 2.4 (handler): collect emitted messages
//
// Run `action`, record each emitted message, and return the action's
// result together with the messages in the order they were emitted.
//
//   collect { emit("a"); emit("b"); 42 }  ==  (42, ["a", "b"])
// ---------------------------------------------------------------------
pub fun collect(action : () -> <emit|e> a) : e (a, list<string>)
  var msgs := []
  with handler
    fun emit(msg)
      msgs := Cons(msg, msgs)
  val r = action()
  (r, msgs.reverse)

// ---------------------------------------------------------------------
// Exercise 2.5 (handler that uses another effect): counting asks
//
// Answer the 1st ask() with 1, the 2nd with 2, and so on. Also, each
// time, emit "ask #k" (k = 1, 2, ...) BEFORE returning the answer.
//
//   collect { ask-counter { ask() + ask() } }  ==  (3, ["ask #1", "ask #2"])
//
// Note the type: `ask` is handled (gone), but `emit` appears in the
// result -- the handler clause itself performs emit. And `emit` also
// appears in the action's type: the action runs in the same context
// as the handler, so it may emit too (compare `emit-to-console` in the
// examples, where `console` appears on both sides).
// ---------------------------------------------------------------------
pub fun ask-counter(action : () -> <ask,emit|e> a) : <emit|e> a
  var i := 0
  with handler
    fun ask()
      i := i + 1
      emit("ask #" ++ i.show)
      i
  action()
