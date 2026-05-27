local Apps = {}

local function syncRegister(app)
    TriggerServerEvent('ls_phone_bridge:server:registerApp', PhoneLink.BuildAppPayload(app))
end

local function syncRemove(appKey)
    TriggerServerEvent('ls_phone_bridge:server:removeApp', appKey)
end

local function refreshFallback()
    PhoneLinkFallback.Refresh(Apps)
end

local function pushAppToClientAdapters(app)
    for _, adapter in ipairs(PhoneLink.GetActiveAdapters()) do
        if not adapter.server then
            PhoneLinkClientAdapters.Add(adapter, app)
        end
    end
end

local function removeAppFromClientAdapters(appKey, owner)
    for _, adapter in pairs(PhoneLink.Phones) do
        if not adapter.server and PhoneLink.IsPhoneResourceRunning(adapter) and PhoneLink.IsAdapterTargeted(adapter) then
            PhoneLinkClientAdapters.Remove(adapter, appKey, owner)
        end
    end
end

local function removeAppInternal(appKey, requireOwner)
    local app = Apps[appKey]
    if not app then
        PhoneLink.LogError(('app key not found: %s'):format(tostring(appKey)))
        return false
    end

    if requireOwner then
        local owner = GetInvokingResource()
        if owner ~= app.owner then
            PhoneLink.LogError(('app key "%s" is owned by %s'):format(appKey, app.owner))
            return false
        end
    end

    Apps[appKey] = nil
    removeAppFromClientAdapters(appKey, app.owner)
    syncRemove(appKey)
    refreshFallback()
    return true
end

local function registerAppInternal(data, owner)
    local ok, err = PhoneLink.ValidateApp(data)
    if not ok then
        PhoneLink.LogError(err)
        return false
    end

    if Apps[data.key] then
        PhoneLink.LogError(('duplicate app key: %s'):format(data.key))
        return false
    end

    local app = {
        key = data.key,
        name = data.name,
        icon = data.icon,
        ui = data.ui,
        metadata = data.metadata or {},
        owner = owner or GetInvokingResource(),
    }

    Apps[data.key] = app
    syncRegister(app)

    if PhoneLink.ShouldUseFallback() then
        refreshFallback()
    else
        pushAppToClientAdapters(app)
    end

    return true
end

function RegisterApp(data)
    return registerAppInternal(data, GetInvokingResource())
end

function RemoveApp(appKey)
    if type(appKey) ~= 'string' or appKey == '' then
        PhoneLink.LogError('app key is required')
        return false
    end
    return removeAppInternal(appKey, true)
end

exports('RegisterApp', RegisterApp)
exports('RemoveApp', RemoveApp)

PhoneLinkFallback.RegisterCallbacks(function()
    PhoneLinkFallback.Close()
end)

PhoneLinkFallback.RegisterControls(function()
    if not PhoneLink.ShouldUseFallback() then
        PhoneLink.LogWarn('Fallback phone command used but a supported phone is active')
        return
    end
    PhoneLinkFallback.Toggle(Apps)
end)

AddEventHandler('onResourceStop', function(resourceName)
    for key, app in pairs(Apps) do
        if app.owner == resourceName then
            removeAppInternal(key, false)
        end
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    local adapter = PhoneLink.GetAdapterByResource(resourceName)
    if not adapter or adapter.server then
        return
    end
    if not PhoneLink.IsAdapterTargeted(adapter) then
        return
    end

    SetTimeout(PhoneLink.REGISTER_DELAY, function()
        if PhoneLink.ShouldUseFallback() then
            refreshFallback()
            return
        end
        PhoneLinkClientAdapters.PushAll(adapter, Apps)
    end)
end)

AddEventHandler('onResourceStop', function(resourceName)
    local adapter = PhoneLink.GetAdapterByResource(resourceName)
    if not adapter or adapter.server then
        return
    end
    PhoneLinkClientAdapters.RemoveAll(adapter, Apps)
    refreshFallback()
end)

CreateThread(function()
    Wait(500)
    PhoneLink.WarnMisconfiguredPhones()
    refreshFallback()
    TriggerEvent('ls_phone_bridge:ready')
end)

RegisterNetEvent('ls_phone_bridge:client:refreshApps', function()
    PhoneLink.WarnMisconfiguredPhones()
    refreshFallback()
end)
