# Phone bridge

**FiveM resource:** `ls_phone_bridge`

Phone bridge is shared Lith infrastructure that lets scripts register phone **Apps**. Server owners pick which supported phone the server uses (or leave it on automatic detection). Phone bridge routes each App through the matching phone adapter, or through the built-in **Fallback phone** when no supported phone is running.

Your script should register embedded NUI only — no per-script phone shells or `/openMyApp` commands. App owners depend on Phone bridge and call `RegisterApp` on the client.

___

# Supported phones

Set `Config.phone.phone` in `config.lua` to `automatic` (default) or a specific **config key** below. Keys use snake_case; they map to the FiveM resource names in the table.

| Config key | FiveM resource | Registration |
|------------|----------------|--------------|
| `yseries` | `yseries` | Client |
| `lb_phone` | `lb-phone` | Client |
| `lb_tablet` | `lb-tablet` | Client |
| `qs_smartphone_pro` | `qs-smartphone-pro` | Client |
| `codem_phone` | `codem-phone` | Client |
| `mov_phone` | `17mov_Phone` | Client |
| `roadphone` | `roadphone` (RoadPhone Pro) | Client |
| `gksphone` | `gksphone` | Server |
| `high_phone` | `high-phone` | Server |

> **`roadphone`** needs RoadPhone Pro with the `AddCustomApp` client export; Apps appear in its App Shop, or preinstalled with `metadata.defaultApp = true`.

> **`automatic`** — register Apps on every supported phone resource that is currently started.  
> **Specific key** — register only on that adapter. If that phone is not running, Phone bridge uses the Fallback phone instead (and logs a warning if another supported phone is running).

___

## Fallback phone (built-in)

When no targeted supported phone is available, Phone bridge exposes its own phone shell (Vue NUI): a home grid of registered Apps and iframe embedding per App.

Configure in `config.lua` under `Config.phone.fallback`:

- `command` — chat command to open the Fallback phone (default `phone`)
- `keybind` / `register_keybind` — optional keybind (default `M`)

Players open Lith Apps from their third-party phone or from this Fallback grid — not from App-owner commands.

___

# Server setup

1. Place `ls_phone_bridge` in your resources folder.
2. Start your chosen phone resource (e.g. `lb-phone`, `yseries`) **or** rely on the Fallback phone.
3. Add to `server.cfg`:

```ini
ensure ls_phone_bridge
# ensure lb-phone   # example: your server's phone script
```

4. Adjust `config.lua` if you need a fixed phone mode or different Fallback command/keybind.

___

# Registering an App

Your script must:

1. Add `dependency 'ls_phone_bridge'` in `fxmanifest.lua`.
2. List NUI files in `files { }` — **no** `ui_page`, **no** player-facing open command.
3. Call `exports['ls_phone_bridge']:RegisterApp({ ... })` on the **client** when your resource starts and again on `ls_phone_bridge:ready` (Phone bridge restart).

### `RegisterApp` fields

| Field | Required | Notes |
|-------|:--------:|-------|
| `key` | yes | Globally unique App key server-wide (e.g. `ls_mining_app`) |
| `name` | yes | Display name in the phone app drawer |
| `icon` | yes | HTTPS URL, e.g `https://cfx-nui-<resource>/html/icons/icon.svg` |
| `ui` | yes | Base NUI URL only, e.g `https://cfx-nui-<resource>/html/index.html` |
| `metadata` | no | Optional table; common keys include `description`, `developer`, `category`, `defaultApp` |

Phone bridge passes metadata keys directly to your preffered 3rd party phone provider.
Returns `true` on success, `false` on validation failure (also logged to console). Duplicate `key` values are rejected.

`exports['ls_phone_bridge']:RemoveApp(appKey)` removes an App before stop (optional; Apps are removed automatically when the owner resource stops).

### Minimal example

```lua
local APP_KEY = 'my_resource_app'
local RESOURCE = GetCurrentResourceName()
local ICON = ('https://cfx-nui-%s/html/icon.svg'):format(RESOURCE)
local UI = ('https://cfx-nui-%s/html/index.html'):format(RESOURCE)

local function registerApp()
    exports['ls_phone_bridge']:RegisterApp({
        key = APP_KEY,
        name = 'My App',
        icon = ICON,
        ui = UI,
        metadata = {
            description = 'Short description for app stores',
            developer = 'Lith.store',
            category = 'utilities',
            defaultApp = false,
        },
    })
end

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= RESOURCE then return end
    registerApp()
end)

AddEventHandler('ls_phone_bridge:ready', function()
    registerApp()
end)
```

**Reference implementations:** `ls_example_ui`, `ls_cookie_clicker` (in the Lith resources folder).

> Do not ship phone adapter code (`AddCustomApp` on lb-phone, etc.) in App owners — Phone bridge owns routing and embedded URL params.

___

# Premium assets

Lith FiveM scripts that register Apps through Phone bridge are available at [lith.store](https://lith.store/).

___

# Contributing

If you maintain a phone resource and want a new **Phone adapter**, or need to fix mapping for an existing supported phone, pull requests are welcome. The goal is to keep Phone bridge compatible with as many server phone setups as possible without App owners touching adapter code.
