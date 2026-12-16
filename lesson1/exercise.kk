// =====================================================================
// Lesson 1 exercises
//
// Replace each stub body (marked TODO) with a real implementation.
// Don't change the signatures -- the tests depend on them.
//
// Check your work:   ./run lesson1/test
// =====================================================================
module lesson1/exercise

// ---------------------------------------------------------------------
// Exercise 1.1: my-sum, the sum of a list
//
//   my-sum([1, 2, 3])  == 6
//   my-sum([])         == 0
//
// Use `match` and recursion (no library functions).
// Note the type: `int` with no effect, i.e. this must be TOTAL.
// ---------------------------------------------------------------------
pub fun my-sum(xs : list<int>) : int
  0 // TODO

// ---------------------------------------------------------------------
// Exercise 1.2: Fibonacci
//
//   fib(0) == 0,  fib(1) == 1,  fib(n) == fib(n-1) + fib(n-2)
//
// Note the `div` effect in the type. Why is it needed here, but not
// for `my-sum`? (Hint: what is the recursion decreasing on?)
// ---------------------------------------------------------------------
pub fun fib(n : int) : div int
  0 // TODO

// ---------------------------------------------------------------------
// Exercise 1.3: safe division
//
//   safe-div(7, 2) == Just(3)
//   safe-div(7, 0) == Nothing
//
// Integer division is `x / y`.
// ---------------------------------------------------------------------
pub fun safe-div(x : int, y : int) : maybe<int>
  Nothing // TODO

// ---------------------------------------------------------------------
// Exercise 1.4: count the elements that satisfy a predicate
//
//   count-if([1, 5, 2, 8], fn(x) x > 3) == 2
//
// The predicate has effect `e`, and so does `count-if`. That means
// a caller may pass a predicate that prints, throws, etc.
// Requirement: call `pred` exactly ONCE per element, from left to right.
// (The tests check this by passing a predicate that records its calls.)
// ---------------------------------------------------------------------
pub fun count-if(xs : list<a>, pred : a -> e bool) : e int
  0 // TODO

// ---------------------------------------------------------------------
// Exercise 1.5: my-last, the last element of a list
//
//   my-last([1, 2, 3]) == Just(3)
//   my-last([])        == Nothing
// ---------------------------------------------------------------------
pub fun my-last(xs : list<a>) : maybe<a>
  Nothing // TODO
