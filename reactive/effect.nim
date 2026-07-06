## reactive/effect — the reactive ENGINE (W6 phase B core, DOM sink deferred).
##
## An `effect` runs its body once, tracking which signals it `get`s, and re-runs
## it whenever any of those signals is `set`. A "render" is just an effect whose
## body writes to a sink; here the sink is `echo`, proving the graph server-side
## with zero browser (w6-plan §6.3, §6.5 phase A).
##
## Usage — the block form (body may reference module-global signals):
##
##   effect:
##     echo "count = ", $get(count)
##
## or the explicit-proc form, when you already have a named `proc ()`:
##
##   proc render() = echo "count = ", $get(count)
##   discard runEffect(render)
##
## nimony note: `body` becomes an anonymous `proc ()` (nimcall). It may read
## top-level `let`/`var` signals directly, but must NOT capture a LOCAL variable
## (nimony lambda-lifting asserts-out on capturing closures — see signal.aowl).

import signal
export signal

proc runEffect*(body: proc ()): Effect =
  ## Register `body` as an effect, run it once (tracking its reads), and return
  ## the Effect handle. Subsequent `set`s on any signal it read re-run it.
  let e = Effect(id: effectCounter, run: body)
  effectCounter = effectCounter + 1
  pushEffect e
  e.run()
  popEffect()
  e

template effect*(body: untyped) =
  ## Sugar: `effect:` <block> — wraps the block as an effect and installs it.
  discard runEffect(proc () = body)
