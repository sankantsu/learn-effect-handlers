# Learning effect handlers in Koka

Each lesson lives in its own folder:

| File | What it is |
|---|---|
| `lessonN/examples.kk` | Worked examples introducing the new concept. Read, run, tweak. |
| `lessonN/exercise.kk` | The exercises: stubs marked `TODO` -- you implement these. |
| `lessonN/solution.kk` | My solutions to the exercises, all tests passing. |
| `lessonN/test.kk` | Tests for the exercises. Don't edit. |

```sh
./run lesson1/examples              # run the examples
./run lesson1/test                  # check exercise.kk (PASS / FAIL per case)
./run --solution lesson1/test       # check solution.kk instead
```

To do a lesson yourself, edit `exercise.kk` and don't look at `solution.kk`.

## Roadmap

1. Koka basics: functions, data types, effect types
2. Your first effects: declare operations, write handlers
3. `ctl` and `resume`: the continuation, called zero, one or two times
4. State, built from a handler (with and without `var`)
5. Generators: push vs pull, saving `resume` for later, `raw ctl` and `finally`
6. Continuations as data: state + choice, breadth-first search, round-robin threads
