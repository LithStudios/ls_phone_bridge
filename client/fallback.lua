PhoneLinkFallback = PhoneLinkFallback or {}

local isOpen = false

local function setFocus(state)
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false)
end

local function buildFallbackApps(appsByKey)
    return PhoneLink.BuildFallbackAppsList(appsByKey, GetCurrentResourceName())
end

function PhoneLinkFallback.Refresh(appsByKey)
    SendNUIMessage({
        action = 'setApps',
        apps = buildFallbackApps(appsByKey),
    })
end

function PhoneLinkFallback.Open(appsByKey)
    isOpen = true
    setFocus(true)
    SendNUIMessage({
        action = 'open',
        apps = buildFallbackApps(appsByKey),
    })
end

function PhoneLinkFallback.Close()
    if not isOpen then
        return
    end
    isOpen = false
    setFocus(false)
    SendNUIMessage({ action = 'close' })
end

function PhoneLinkFallback.Toggle(appsByKey)
    if isOpen then
        PhoneLinkFallback.Close()
    else
        PhoneLinkFallback.Open(appsByKey)
    end
end

function PhoneLinkFallback.IsOpen()
    return isOpen
end

function PhoneLinkFallback.RegisterControls(openFn)
    local fallback = Config.phone and Config.phone.fallback or {}
    local command = fallback.command or 'phone'

    RegisterCommand(command, function()
        openFn()
    end, false)

    if fallback.register_keybind and fallback.keybind and fallback.keybind ~= '' then
        RegisterKeyMapping(command, 'Open Phone Link fallback phone', 'keyboard', fallback.keybind)
    end
end

function PhoneLinkFallback.RegisterCallbacks(closeFn)
    RegisterNUICallback('closePhone', function(_, cb)
        closeFn()
        cb({ ok = true })
    end)

    RegisterNUICallback('getGameTime', function(_, cb)
        cb({
            hours = GetClockHours(),
            minutes = GetClockMinutes(),
        })
    end)

    RegisterNUICallback('phoneLinkReady', function(_, cb)
        cb({ ok = true })
    end)
end
