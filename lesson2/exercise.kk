// =====================================================================
// Lesson 2 exercises
//
// The effects are declared for you below. Your job: write handlers
// (2.1, 2.4, 2.5) and effectful programs (2.2, 2.3).
//
// Each stub compiles but gives wrong answers. Replace the parts marked
// TODO. Don't change the signatures -- the tests depend on them.
//
// Check your work:   ./run lesson2/test
// =====================================================================
module lesson2/exercise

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
  with handler
    fun ask() 0 // TODO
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
  [] // TODO

// ---------------------------------------------------------------------
// Exercise 2.3 (program): sum until zero
//
// Keep calling ask() and summing the answers. Stop as soon as an answer
// is 0, and return the sum. Don't ask again after you see the 0.
//
//   ask-from-list([3, 4, 5]) { sum-until-zero() }  ==  12
// ---------------------------------------------------------------------
pub fun sum-until-zero() : <ask,div> int
  0 // TODO

// ---------------------------------------------------------------------
// Exercise 2.4 (handler): collect emitted messages
//
// Run `action`, record each emitted message, and return the action's
// result together with the messages in the order they were emitted.
//
//   collect { emit("a"); emit("b"); 42 }  ==  (42, ["a", "b"])
// ---------------------------------------------------------------------
pub fun collect(action : () -> <emit|e> a) : e (a, list<string>)
  with handler
    fun emit(msg) () // TODO
  (action(), []) // TODO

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
  with handler
    fun ask()
      emit("TODO") // TODO
      0            // TODO
  action()
