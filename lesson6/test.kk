// Tests for lesson6/exercise.kk.   Run:  ./run lesson6/test
import lib/check
import lesson6/exercise

// A program that adds 1 to the state before each flip, and 1 at the end.
fun walk() : <nondet,state<int>> bool
  set(get() + 1)
  val b = flip()
  set(get() + 1)
  val c = flip()
  set(get() + 1)
  b && c

// Like walk, but returns the counter it sees at the end of its branch.
fun walk-get() : <nondet,state<int>> int
  set(get() + 1)
  val _ = flip()
  set(get() + 1)
  get()

// A small finite tree:  depth 1: 3;  depth 2: 1, 2.
fun small() : nondet int
  if flip() then (if flip() then 1 else 2) else 3

effect say
  fun say(s : string) : ()

// Collect everything said, in order.
fun log-of(action : () -> <say|e> ()) : e list<string>
  var log := []
  with handler
    return(_)  log
    fun say(s) log := log ++ [s]
  action()

fun t1() : <pause,say> ()
  say("a1")
  pause()
  say("a2")

fun t2() : <pause,say> ()
  say("b1")
  pause()
  say("b2")
  pause()
  say("b3")

fun spawn-finishes() : say ()
  val th = spawn { say("only") }
  match th
    Finished  -> say("finished")
    Paused(_) -> say("paused")

fun spawn-resumes() : say ()
  val th = spawn(t1)
  match th
    Paused(k) ->
      say("between")
      val _ = k()
      ()
    Finished  -> say("wrong")

fun main()
  println("Exercise 6.1: explore-shared")
  check("explore-shared(walk)", explore-shared(walk), ([True, False, False, False], 7))
  check("explore-shared(walk-get)", explore-shared(walk-get), ([2, 3], 3))
  check("explore-shared, no flips", explore-shared { set(get() + 5); "x" }, (["x"], 5))

  println("Exercise 6.2: explore-separate")
  check("explore-separate(walk)", explore-separate(walk),
        [(True, 3), (False, 3), (False, 3), (False, 3)])
  check("explore-separate(walk-get)", explore-separate(walk-get), [(2, 2), (2, 2)])
  check("explore-separate, dead end",
        explore-separate { set(1); if flip() then dead-end() else set(2); "y" }, [("y", 2)])

  println("Exercise 6.3: bfs-take")
  check("bfs-take(3, small)", bfs-take(3, to-tree(small)), [3, 1, 2])
  check("bfs-take(2, small)", bfs-take(2, to-tree(small)), [3, 1])
  check("bfs-take(10, small)", bfs-take(10, to-tree(small)), [3, 1, 2])
  check("bfs-take(0, small)", bfs-take(0, to-tree(small)), [])
  check("bfs-take skips dead ends",
        bfs-take(5, to-tree { if flip() then dead-end() else (if flip() then 1 else dead-end()) }), [1])
  check("bfs-take of a single leaf", bfs-take(1, to-tree { 42 }), [42])
  var forced := 0
  val tr = to-tree
    forced := forced + 1
    if flip() then
      forced := forced + 1
      1
    else
      forced := forced + 1
      2
  val r = bfs-take(1, tr)
  check("bfs-take(1) result", r, [1])
  check("bfs-take(1) runs only what it needs", forced, 2)

  println("Exercise 6.4: nat")
  check("bfs-take(4, nat)", bfs-take(4, to-tree(nat)), [0, 1, 2, 3])
  check("bfs-take(1, nat)", bfs-take(1, to-tree(nat)), [0])
  check("nat is unbounded",
        bfs-take(1, to-tree { val n = nat(); if n == 20 then n else dead-end() }), [20])

  println("Exercise 6.5: find-pair")
  check("find-pair(7, 12)", find-pair(7, 12), (3, 4))
  check("find-pair(5, 6)", find-pair(5, 6), (2, 3))
  check("find-pair(0, 0)", find-pair(0, 0), (0, 0))
  check("find-pair(8, 16)", find-pair(8, 16), (4, 4))
  check("find-pair(10, 9)", find-pair(10, 9), (1, 9))

  println("Exercise 6.6: spawn / round-robin")
  check("spawn: runs to the first pause",
        log-of { val _ = spawn(t1); () }, ["a1"])
  check("spawn: finishes", log-of(spawn-finishes), ["only", "finished"])
  check("spawn: paused, then resumed", log-of(spawn-resumes), ["a1", "between", "a2"])
  check("round-robin([t1, t2])", log-of { round-robin([t1, t2]) },
        ["a1", "b1", "a2", "b2", "b3"])
  check("round-robin([t2, t1])", log-of { round-robin([t2, t1]) },
        ["b1", "a1", "b2", "a2", "b3"])
  check("round-robin([])", log-of { round-robin([]) }, [])
  check("round-robin, no pauses", log-of { round-robin([{ say("x") }, { say("y") }]) },
        ["x", "y"])
  check("round-robin, three threads", log-of {
          round-robin([t1, { say("c1"); pause(); say("c2") }, t1]) },
        ["a1", "c1", "a1", "a2", "c2", "a2"])
