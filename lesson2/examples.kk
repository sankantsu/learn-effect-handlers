// =====================================================================
// Lesson 2: Your first effects
//
// Run me:   ./run lesson2/examples
//
// An EFFECT is a set of OPERATIONS that a function can call without
// knowing how they are implemented. A HANDLER supplies the
// implementation, from the outside, at the call site.
//
// Rough analogy: an effect is like an interface, a handler is like an
// implementation of it, and the effect type makes sure every operation
// gets handled before the program runs.
// =====================================================================

// ---------------------------------------------------------------------
// 1. Declaring an effect
//
// `ask` has one operation, `ask()`, which returns an int.
// Only its TYPE is given here -- no implementation.
// ---------------------------------------------------------------------

effect ask
  fun ask() : int

// Using it: just call `ask()`. The type now mentions `ask`,
// exactly like `console` in lesson 1. Effects you declare are
// first-class citizens of the type system, just like built-in ones.
fun add-two-asks() : ask int
  ask() + ask()

// ---------------------------------------------------------------------
// 2. Handling an effect
//
//   with handler
//     fun ask() 42
//   <code that may call ask()>
//
// means: "run the rest of this block; whenever it calls ask(),
// answer 42". The `ask` effect is REMOVED from the type of the block.
// ---------------------------------------------------------------------

fun example-basic() : console ()
  with handler
    fun ask() 42
  val r = add-two-asks()           // ask() is answered by the handler
  println("add-two-asks with ask=42 : " ++ r.show)

// Try this: delete the two `with handler` lines above and re-run.
// The compiler rejects it: the body now has effect <ask,console>, but
// the signature promises only `console`. An unhandled effect is a
// TYPE ERROR -- you can never "forget" a handler at runtime.
// (Removing `: console ()` doesn't help either: `main` may only have
// effects the runtime itself can run, like console, div and exn.)

// ---------------------------------------------------------------------
// 3. Same program, different handlers
//
// The function `add-two-asks` never changes. The CALLER decides what
// `ask()` means. Here `answering` packages a handler as a reusable
// function: it takes the code to run (`action`) and handles its `ask`.
//
// Look at the type:  action : () -> <ask|e> a   and the result  e a.
//   <ask|e> is a ROW: "ask, plus whatever other effects e".
//   The handler removes `ask` and leaves `e` alone.
// ---------------------------------------------------------------------

fun answering(n : int, action : () -> <ask|e> a) : e a
  with handler
    fun ask() n
  action()

fun example-different-handlers() : console ()
  println("answering 1  : " ++ answering(1, add-two-asks).show)
  println("answering 10 : " ++ answering(10, add-two-asks).show)
  // Trailing-lambda style, which reads like a block:
  val r = answering(100) fn()
    add-two-asks() * 2
  println("answering 100, doubled : " ++ r.show)

// ---------------------------------------------------------------------
// 4. Operations with arguments, and handlers with effects
//
// `emit` takes a message and returns nothing.
// ---------------------------------------------------------------------

effect emit
  fun emit(msg : string) : ()

fun greet-twice(name : string) : emit ()
  emit("Hello, " ++ name)
  emit("Bye, " ++ name)

// Handler 1: print every message.
// The handler body itself uses `console`, so `console` stays in the
// result type.
fun emit-to-console(action : () -> <emit,console|e> a) : <console|e> a
  with handler
    fun emit(msg) println("  [emit] " ++ msg)
  action()

// Handler 2: collect messages in a list instead of printing.
// `var` is local mutable state (lesson 1). The handler clause can
// update it, because the clause runs inside this function.
fun emit-to-list(action : () -> <emit|e> ()) : e list<string>
  var msgs := []
  with handler
    fun emit(msg) msgs := Cons(msg, msgs)
  action()
  msgs.reverse

fun example-emit() : console ()
  println("greet-twice, printed:")
  emit-to-console { greet-twice("Koka") }
  // { ... } is shorthand for fn() { ... } -- a function with no arguments.

  val msgs = emit-to-list { greet-twice("Koka") }
  println("greet-twice, collected: " ++ msgs.show)

// ---------------------------------------------------------------------
// 5. Several effects at once
//
// A function can use several effects; the type lists all of them.
// Each handler removes one.
// ---------------------------------------------------------------------

fun report() : <ask,emit> ()
  val x = ask()
  emit("got " ++ x.show)
  val y = ask()
  emit("got " ++ y.show)

fun example-two-effects() : console ()
  val msgs = emit-to-list
    answering(7)
      report()
  println("report: " ++ msgs.show)

// ---------------------------------------------------------------------
// 6. Nested handlers: the innermost one wins
//
// When an operation is called, Koka looks for the NEAREST enclosing
// handler for that effect -- like the nearest `catch` for an exception,
// or the nearest binding in dynamic scoping.
// ---------------------------------------------------------------------

fun example-nesting() : console ()
  val r = answering(1)
    val a = ask()                    // -> 1 (outer handler)
    val b = answering(2) { ask() }   // -> 2 (inner handler is nearer)
    val c = ask()                    // -> 1 (inner handler is gone)
    [a, b, c]
  println("nesting: " ++ r.show)

// ---------------------------------------------------------------------
// 7. A handler clause can itself call operations
//
// Inside the clause `fun ask() ...`, we are no longer "inside" this
// handler: an `ask()` there goes to the NEXT handler outward.
// This lets a handler modify or forward an effect.
// ---------------------------------------------------------------------

fun example-forwarding() : console ()
  val r = answering(10)
    with handler
      fun ask() ask() + 1   // this inner ask() goes to answering(10)
    ask() * 100             // this ask() goes to the nearer handler
  println("forwarding: " ++ r.show)

// ---------------------------------------------------------------------
// main
// ---------------------------------------------------------------------

fun main()
  example-basic()
  example-different-handlers()
  example-emit()
  example-two-effects()
  example-nesting()
  example-forwarding()
