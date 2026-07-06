## reactive/signal — the fine-grained reactive PRIMITIVE (W6 phase A).
##
##   import aoughwl/reactive/reactive
##
##   let count = signal(0)
##   effect:
##     echo "count = ", $get(count)   # reads register this effect as a dependent
##   set(count, get(count) + 1)       # write → every dependent re-runs
##
## This is the belief-layer/JTMS pattern (w6-plan §3.2, §4.4) specialised to
## runtime VALUES: a `Signal[T]` is a mutable cell holding a value plus the list
## of effects that read it (its justification edges). Reading inside a running
## effect subscribes that effect; writing invalidates and re-runs the subscribers.
## There is no re-render and no positional key re-finding — cells are created once
## and reached directly — so the old "complicated" key-injector never exists here.
##
## nimony constraints honoured (see project memory / w6 gotchas):
##  * effects are `proc ()` (nimcall), NOT `{.closure.}` — nimony's lambda-lifting
##    asserts-out on a capturing closure, so an effect body may reference module
##    GLOBALS (a `let`/`var` signal at top level) but must not capture LOCALS.
##  * these procs touch the global tracking stack, so they are `proc`, never `func`.
##  * no `$seq`/`join` sugar; dependent de-dup is a hand-rolled linear scan.

type
  Effect* = ref object
    ## A reactive computation. `run` is re-invoked whenever any signal it read
    ## changes. `id` gives it identity so a signal can de-dup its dependents.
    id*: int
    run*: proc ()

  Signal*[T] = ref object
    ## A reactive cell: a current `value` plus the effects that depend on it.
    value*: T
    deps*: seq[Effect]

# --- the tracking stack (w6-plan §4.4: the "currently-running effect") --------
# A stack (not a single slot) so effects can nest: an inner effect pushes, runs,
# and pops, restoring the outer effect as the tracking target.
var currentEffect*: seq[Effect] = @[]
var effectCounter*: int = 0        # mints the next Effect.id

proc pushEffect*(e: Effect) =
  ## Make `e` the effect that subsequent `get`s subscribe to.
  currentEffect.add e

proc popEffect*() =
  if currentEffect.len > 0:
    discard currentEffect.pop()

# --- the primitive ------------------------------------------------------------
proc signal*[T](init: T): Signal[T] =
  ## Create a cell holding `init`, with no dependents yet.
  Signal[T](value: init, deps: @[])

proc get*[T](s: Signal[T]): T =
  ## Read the value AND, if an effect is running, register it as a dependent
  ## (de-duplicated by id, so re-runs never grow the list). This auto-subscription
  ## is the whole "everything is reactive, no explicit deps" surface.
  if currentEffect.len > 0:
    let e = currentEffect[currentEffect.len - 1]   # the effect currently running
    var found = false
    for d in s.deps:
      if d.id == e.id:
        found = true
    if not found:
      s.deps.add e
  s.value

proc set*[T](s: Signal[T], v: T) =
  ## Write the value and notify: re-run every dependent effect. We iterate a
  ## SNAPSHOT of the dependents because a re-running effect may re-subscribe
  ## (mutating `s.deps`) while we walk it.
  s.value = v
  var pending = s.deps
  for d in pending:
    pushEffect d
    d.run()
    popEffect()
