# Phone Link

Shared infrastructure that lets Lith scripts register phone apps once. Server owners configure which Supported phone the server uses; Phone Link routes each App through the matching Phone adapter, or to the Fallback phone when that phone is not running.

**Scope:** New Lith releases only. Existing scripts (e.g. `ls_mining`) are not migrated; Phone Link is the standard integration path going forward.

## Language

**App**:
A registerable entry with a globally unique key, display name, icon, base NUI URL, and optional `metadata` table. Phone Link appends embedded-mode query params (`phone_mode=1`, and host-specific params like `phone_host=lb-tablet`) when registering with Phone adapters. Common metadata fields (`description`, `developer`, `size`, `category`, etc.) are mapped automatically; adapter-specific overrides use explicit keys inside `metadata`.
_Avoid_: Application, plugin, module

**App key**:
The globally unique identifier for an App across the entire server. Two registrations with the same key are rejected.
_Avoid_: identifier, app id, slug

**App owner**:
The Lith resource that registered an App. Future Lith releases ship embedded NUI only (no native phone shell or player-facing open command); Phone Link is the sole entry point via a Supported phone or the Fallback phone. App owners declare a hard dependency on Phone Link in their fxmanifest. When the App owner stops, Phone Link automatically removes that App.
_Avoid_: source resource, caller

**RegisterApp**:
Client-side export that adds an App to Phone Link. Returns `true` on success, `false` on validation failure (duplicate key, missing required fields); failures are also logged to console. Phone Link registers on client-side Phone adapters immediately and syncs to the server for server-side adapters (e.g. gksphone, high-phone).
_Avoid_: AddApp, CreateApp

**RemoveApp**:
Client-side export that explicitly removes an App by key before the App owner stops. Returns `true`/`false` on the same contract as RegisterApp. Teardown is synced to both client and server adapters.
_Avoid_: UnregisterApp, DeleteApp

**App registry**:
Phone Link's in-memory store of all registered Apps. Phone Link re-pushes the full registry to Phone adapters when a Supported phone resource starts or restarts, and removes Apps from adapters when a Supported phone stops. When Phone Link itself restarts, it emits `ls_phone_link:ready` so App owners re-call `RegisterApp`.
_Avoid_: app list, app cache

**Configured phone**:
The phone mode set in `Config.phone.phone` using snake_case keys (`automatic`, `lb_phone`, `lb_tablet`, `yseries`, etc.). Default is `automatic` — register on every running Supported phone. When set to a specific key, register only on that Phone adapter. Config keys map internally to FiveM resource names (e.g. `lb_tablet` → `lb-tablet`).
_Avoid_: active phone, phone mode, phone script

**Phone adapter**:
The integration layer that maps a registered App onto a specific Supported phone resource.
_Avoid_: integration, phone provider

**Fallback phone**:
Phone Link's own phone shell (Vue + Vite NUI, device frame ported from `ls_mining_source`), used when no target phone is available. Opened via `Config.phone.fallback` (command, optional keybind). Home view shows a grid of registered Apps; opening an App loads its NUI in an iframe inside the frame (top-bar back returns to the home grid). Phone Link appends `phone_mode=1&phone_host=ls_phone_link` to App URLs in this context.
_Avoid_: default phone, custom phone, built-in phone

**Supported phone**:
A third-party phone resource that Phone Link has a Phone adapter for. v1 adapters: `yseries`, `lb_phone`, `lb_tablet`, `qs_smartphone_pro`, `codem_phone`, `mov_phone`, `gksphone`, `high_phone`.
_Avoid_: detected phone, phone script

## Example dialogue

> **Dev:** I'm adding a mining stats UI — do I register it as an App?
>
> **Expert:** Yes. Give it a globally unique App key like `ls_mining_app`, plus name, icon, and ui. Phone Link handles lb-phone, yseries, or the fallback phone — you don't pick.
>
> **Dev:** Can two scripts share the same key?
>
> **Expert:** No. App keys must be unique server-wide; the second registration is rejected.
>
> **Dev:** Do I ship a `/myScriptPhone` command?
>
> **Expert:** No — embed NUI only. Players open your App through their phone or Phone Link's Fallback grid.
