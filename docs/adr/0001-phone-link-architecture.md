# Phone Link centralises Lith app registration

Lith scripts historically duplicated phone adapter code per resource (`phone_integrations.lua` in each script). Phone Link replaces that with a single framework: App owners call `RegisterApp` once on the client, and Phone Link routes the App to third-party phone adapters or a built-in Fallback phone shell.

**Decisions:** Client-only exports (`RegisterApp`, `RemoveApp`) with server sync for server-side adapters (`gksphone`, `high_phone`). Phone Link owns embedded URL params (`phone_mode=1`, `phone_host`). `Config.phone.phone` defaults to `automatic` (register on all running adapters); a specific snake_case key targets one adapter. Fallback uses a Vue shell ported from `ls_mining_source` with iframe Apps when no target phone is available. Future Lith releases ship embedded NUI only and depend on Phone Link; existing scripts are not migrated. App owners use a hard fxmanifest dependency; Phone Link emits `ls_phone_link:ready` after restart so owners re-register. The in-memory App registry re-syncs when phone resources start or stop.

**Considered:** Per-script native phone shells and soft dependency with consumer-side retry queues — rejected to keep consumers dumb and avoid duplicated frame logic.

**Consequences:** Restarting Phone Link clears the registry until App owners handle `ls_phone_link:ready`. Specific phone mode uses Fallback even if another supported phone is running (misconfiguration is logged).
