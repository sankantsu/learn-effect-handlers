// Tests for lesson4/exercise.kk.   Run:  ./run lesson4/test
import lib/check
import lesson4/exercise

fun main()
  println("Exercise 4.1: run-state")
  check("run-state(5) { set(get()*2); \"ok\" }",
        run-state(5) { set(get() * 2); "ok" }, ("ok", 10))
  check("run-state(7) { get() }", run-state(7) { get() }, (7, 7))
  check("run-state with strings",
        run-state("a") { set(get() ++ "b"); set(get() ++ "c"); (get() : string).count },
        (3, "abc"))
  check("nested run-state: inner state is separate",
        run-state(1) { val inner = run-state(100) { set(get() + 1); get() }; set(get() + 10); inner },
        ((101, 101), 11))

  println("Exercise 4.2: number-list")
  check("number-list([\"a\",\"b\"]) from 10",
        run-state(10) { number-list(["a", "b"]) }, ([(10, "a"), (11, "b")], 12))
  check("number-list([]) from 3",
        run-state(3) { number-list([] : list<string>) }, ([], 3))
  check("number-list twice continues numbering",
        run-state(0) { (number-list(['x']), number-list(['y', 'z'])) },
        (([(0, 'x')], [(1, 'y'), (2, 'z')]), 3))

  println("Exercise 4.3: run-state-pure")
  check("run-state-pure(5) { set(get()*2); \"ok\" }",
        run-state-pure(5) { set(get() * 2); "ok" }, ("ok", 10))
  check("run-state-pure(7) { get() }", run-state-pure(7) { get() }, (7, 7))
  check("run-state-pure with no operations",
        run-state-pure(9) { "nothing" }, ("nothing", 9))
  check("run-state-pure with number-list",
        run-state-pure(10) { number-list(["a", "b"]) }, ([(10, "a"), (11, "b")], 12))
  check("nested run-state-pure: inner state is separate",
        run-state-pure(1) { val inner = run-state-pure(100) { set(get() + 1); get() }; set(get() + 10); inner },
        ((101, 101), 11))

  println("Exercise 4.4: withdraw-all")
  check("withdraw [30,50] from 100",
        run-state(100) { to-either { withdraw-all([30, 50]) } }, (Right(()), 20))
  check("withdraw [] from 5",
        run-state(5) { to-either { withdraw-all([]) } }, (Right(()), 5))
  check("withdraw exactly the balance",
        run-state(40) { to-either { withdraw-all([40]) } }, (Right(()), 0))
  check("withdraw [30,50] from 70 fails at 50",
        run-state(70) { to-either { withdraw-all([30, 50]) } },
        (Left("insufficient funds: need 50, have 40"), 40))
  check("withdraw stops at the first failure",
        run-state(10) { to-either { withdraw-all([20, 5]) } },
        (Left("insufficient funds: need 20, have 10"), 10))

  println("Exercise 4.5: keep-on-failure / rollback-on-failure")
  check("keep-on-failure(100, [30,50])",
        keep-on-failure(100, [30, 50]), (Right(()), 20))
  check("keep-on-failure(70, [30,50])",
        keep-on-failure(70, [30, 50]), (Left("insufficient funds: need 50, have 40"), 40))
  check("rollback-on-failure(100, [30,50])",
        rollback-on-failure(100, [30, 50]), Right(((), 20)))
  check("rollback-on-failure(70, [30,50])",
        rollback-on-failure(70, [30, 50]), Left("insufficient funds: need 50, have 40"))
