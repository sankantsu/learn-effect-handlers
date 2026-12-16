// =====================================================================
// Lesson 3 exercises: my solutions
//
// The problems, with stubs, are in exercise.kk.
//
// Two effects are declared for you:
//   failure  -- one operation that never resumes (like an exception)
//   nondet   -- choose a bool, or give up on the current branch
//
// Check them:   ./run --solution lesson3/test
// =====================================================================
module lesson3/solution

pub effect failure
  ctl fail(msg : string) : a

pub effect nondet
  ctl flip() : bool        // "both": the handler decides which run(s) happen
  ctl dead-end() : a       // this branch has no result

// ---------------------------------------------------------------------
// Exercise 3.1 (handler): failure -> either
//
// Run `action`. If it finishes with x, return Right(x).
// If it calls fail(msg), stop it and return Left(msg).
//
//   to-either { 1 + 2 }                       == Right(3)
//   to-either { fail("boom"); 1 }             == Left("boom")
//
// The skeleton shows the clause syntax; fill in the bodies.
// ---------------------------------------------------------------------
pub fun to-either(action : () -> <failure|e> a) : e either<string, a>
  with handler
    return(x)     Right(x)
    ctl fail(msg) Left(msg)
  action()

// ---------------------------------------------------------------------
// Exercise 3.2 (program): sum of divisions
//
// For each pair (x, y) in order, compute x / y, and return the sum.
// If some y is 0, fail with the message "division by zero: x/0"
// (with the actual x) -- and do not look at the remaining pairs.
//
//   to-either { sum-div([(10, 2), (9, 3)]) }   == Right(8)
//   to-either { sum-div([(1, 1), (5, 0)]) }    == Left("division by zero: 5/0")
//
// Pattern for pairs:  Cons((x, y), rest) -> ...
// ---------------------------------------------------------------------
pub fun sum-div(pairs : list<(int, int)>) : failure int
  match pairs
    Nil -> 0
    Cons((x, y), rest) ->
      if y == 0 then
        fail("division by zero: " ++ x.show ++ "/" ++ y.show)
      else
        (x / y) + sum-div(rest)

// ---------------------------------------------------------------------
// Exercise 3.3 (handler): all results
//
// Collect the results of ALL runs, in order:
//   - flip()     : run the rest with True, then with False; combine
//   - dead-end() : this run contributes no result
//
//   all-results { flip() }                    == [True, False]
//   all-results { if flip() then 1 else 2 }   == [1, 2]
//   all-results { if flip() then dead-end() else 2 }  == [2]
// ---------------------------------------------------------------------
pub fun all-results(action : () -> <nondet|e> a) : e list<a>
  with handler
    return(x)      [x]
    ctl flip()     resume(True) ++ resume(False)
    ctl dead-end() []
  action()

// ---------------------------------------------------------------------
// Exercise 3.4 (program): pick an element
//
// Nondeterministically pick an element of `xs`:
//   - empty list: dead-end()
//   - otherwise:  flip(); on True pick the head, on False pick from
//                 the tail
//
//   all-results { pick([1, 2, 3]) }   == [1, 2, 3]
//
// Notice: `pick` contains no loop over "all elements", and no list of
// results. It just makes ONE choice -- the handler explores them all.
// ---------------------------------------------------------------------
pub fun pick(xs : list<a>) : nondet a
  match xs
    Nil -> dead-end()
    Cons(x, tail) ->
      val b = flip()
      if b then x else pick(tail)

// ---------------------------------------------------------------------
// Exercise 3.5 (handler): first result only (backtracking search)
//
// Like all-results, but return only the FIRST result, and do no more
// work than needed:
//   - flip(): try the rest with True. Only if that gives no result,
//     try it with False.
//   - dead-end(): no result.
//
//   first-result { if flip() then dead-end() else 2 }   == Just(2)
//   first-result { dead-end() }                        == Nothing
//
// The tests check that you don't explore the False branch when the
// True branch already found a result.
// ---------------------------------------------------------------------
pub fun first-result(action : () -> <nondet|e> a) : e maybe<a>
  with handler
    return(x) Just(x)
    ctl flip()
      match resume(True)
        Nothing -> resume(False)
        r -> r
    ctl dead-end() Nothing
  action()
