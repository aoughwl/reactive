# reactive

Fine-grained reactive **signals** for nimony — the state layer behind
[aoughwl](https://github.com/aoughwl)'s reactive websites. Stdlib-only, no
substrate dependency.

```nim
import reactive

let count = signal(0)

proc render() =           # an effect: re-runs whenever a signal it read changes
  echo "count is ", get(count)
effect(render)            # prints "count is 0", and tracks `count`

set(count, get(count) + 1)  # render() re-runs automatically → "count is 1"
```

## Model

* `signal(init)` — a reactive cell.
* `get(s)` — read the value; inside an `effect`, this **subscribes** the effect
  to `s`.
* `set(s, v)` — write; every effect that read `s` re-runs.
* `effect(p)` — run `p` once, tracking which signals it reads, and re-run it on
  any of their changes.

There is **no explicit state declaration** and no manual dependency lists — the
dependency graph is discovered by which signals an effect actually reads. This
is the React-model reactivity done with dependency tracking instead of keys.

> **Nimony note.** Effects are plain `nimcall` procs over top-level signals
> (capturing closures currently crash the nimony compiler — see the fix in
> issue #2115). Fine-grained tracking means that limitation costs you nothing.

## Provenance

Generated `.nim` mirror of the `.aowl` sources in the aoughwl monorepo
(`packs/aoughwl/reactive/`).

## License

MIT.
