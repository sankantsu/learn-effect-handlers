// =====================================================================
// Lesson 1: Koka basics -- just enough syntax to start
//
// Run me:   ./run lesson1/examples
//
// Read top to bottom. Change things and re-run!
// =====================================================================

// ---------------------------------------------------------------------
// 1. Functions and types
//
// Indentation is the block structure (like Python / Haskell).
// The last expression in a block is the result -- there is no `return`.
// ---------------------------------------------------------------------

fun square(x : int) : int
  x * x

// The result type can be left out; Koka infers it.
// (Here `+` works on several types, so the parameters need annotations.)
fun add(x : int, y : int)
  x + y

// ---------------------------------------------------------------------
// 2. The key idea: types also say which EFFECTS a function may perform
//
//   fun f(...) : int           -- `total`: no side effects at all
//   fun f(...) : console int   -- may print to the console
//   fun f(...) : exn int       -- may throw an exception
//   fun f(...) : div int       -- may not terminate (divergence)
//   fun f(...) : <console,exn> int  -- several effects: a ROW of effects
//
// The effect is written just before the result type.
// ---------------------------------------------------------------------

fun greet(name : string) : console ()
  println("Hello, " ++ name ++ "!")

// Try this: change `: console ()` above to `: ()` and run again.
// The compiler rejects it -- printing is an effect, and `()` alone
// claims the function is total.

// Recursion that Koka can't prove terminates gets the `div` effect.
fun countdown(n : int) : div list<int>
  if n <= 0 then [] else Cons(n, countdown(n - 1))

// ---------------------------------------------------------------------
// 3. Data types and pattern matching
// ---------------------------------------------------------------------

type shape
  Square(side : int)
  Rect(width : int, height : int)

fun area(s : shape) : int
  match s
    Square(a)  -> a * a
    Rect(w, h) -> w * h

// Lists are built from Nil and Cons. `[1,2,3]` is shorthand for
// Cons(1, Cons(2, Cons(3, Nil))).
// Recursion on a list's tail is structural, so Koka knows it terminates:
// this function is total (no `div`).
fun my-length(xs : list<a>) : int
  match xs
    Nil          -> 0
    Cons(_, xx)  -> 1 + my-length(xx)

// `maybe<a>` is an optional value: Nothing or Just(x).
fun head-or(xs : list<a>, default : a) : a
  match xs
    Cons(x, _) -> x
    Nil        -> default

// ---------------------------------------------------------------------
// 4. Higher-order functions and effect POLYMORPHISM
//
// `e` is an effect variable: `apply-twice` has whatever effect `f` has.
// Pass it a pure function -> the call is pure.
// Pass it a printing function -> the call has `console`.
// ---------------------------------------------------------------------

fun apply-twice(f : a -> e a, x : a) : e a
  f(f(x))

// ---------------------------------------------------------------------
// 5. Handy syntax
// ---------------------------------------------------------------------

fun syntax-demo() : console ()
  // `val` is an immutable local binding
  val xs = [1, 2, 3, 4]

  // Dot syntax: `xs.map(f)` means `map(xs, f)`
  val doubled = xs.map(fn(x) x * 2)

  // Trailing lambda: the last function argument can go after the call
  val evens = xs.filter fn(x)
    x % 2 == 0

  println("doubled = " ++ doubled.show)
  println("evens   = " ++ evens.show)

  // `var` is a local mutable variable. It uses a `local` state effect,
  // but Koka sees it can't escape the function, so the effect is hidden.
  var total := 0
  xs.foreach fn(x)
    total := total + x
  println("total   = " ++ total.show)

// ---------------------------------------------------------------------
// main
// ---------------------------------------------------------------------

fun main()
  println("square(7)        = " ++ square(7).show)
  println("add(2, 3)        = " ++ add(2, 3).show)
  greet("Koka")
  println("countdown(5)     = " ++ countdown(5).show)
  println("area(Rect(2,3))  = " ++ area(Rect(2, 3)).show)
  println("my-length        = " ++ my-length(['a', 'b', 'c']).show)
  println("head-or([], 0)   = " ++ head-or([], 0).show)

  // Pure use of apply-twice
  println("apply-twice pure = " ++ apply-twice(fn(x) x + 10, 1).show)

  // Effectful use: the lambda prints, so this call has `console`
  val r = apply-twice(fn(x : int)
    println("  (called with " ++ x.show ++ ")")
    x * 3
  , 1)
  println("apply-twice eff  = " ++ r.show)

  syntax-demo()
