## reactive — fine-grained reactive core for aoughwl2 (W6 phases A–C, no DOM).
##
##   import aoughwl/reactive/reactive
##
## Re-exports the signal primitive (`signal`/`get`/`set`, `Signal[T]`) and the
## effect engine (`effect:` / `runEffect`). This is the SolidJS/Svelte-shaped
## signals model recommended by w6-plan §4: state cells created once and reached
## by reference (no re-render, no positional key re-finding). It is standalone —
## it does not depend on the web/DSL — and is driven server-side via `echo`; the
## live-DOM sink (phase D) is deferred until the JS backend matures.
##
## See `scripts/counter_core.aowl` for the counter proven without a DOM.

import reactive/signal
import reactive/effect
export signal, effect
