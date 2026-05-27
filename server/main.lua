local Apps = {}

local function storeApp(payload)
    Apps[payload.key] = {
        key = payload.key,
        name = payload.name,
        icon = payload.icon,
        ui = payload.ui,
        metadata = payload.metadata or {},
        owner = payload.owner,
    }
end

local function pushAppToServerAdapters(app)
    for _, adapter in ipairs(PhoneLink.GetActiveAdapters()) do
        if adapter.server then
            PhoneLinkServerAdapters.Add(adapter, app)
        end
    end
end

local function removeAppFromServerAdapters(appKey)
    for _, adapter in pairs(PhoneLink.Phones) do
        if adapter.server and PhoneLink.IsPhoneResourceRunning(adapter) and PhoneLink.IsAdapterTargeted(adapter) then
            PhoneLinkServerAdapters.Remove(adapter, appKey)
        end
    end
end

local function refreshClientTargets(source)
    if source then
        TriggerClientEvent('ls_phone_bridge:client:refreshApps', source)
    else
        TriggerClientEvent('ls_phone_bridge:client:refreshApps', -1)
    end
end

local function refreshServerAdapters()
    PhoneLink.WarnMisconfiguredPhones()

    if PhoneLink.ShouldUseFallback() then
        return
    end

    for _, adapter in ipairs(PhoneLink.GetActiveAdapters()) do
        if adapter.server then
            PhoneLinkServerAdapters.PushAll(adapter, Apps)
        end
    end
end

RegisterNetEvent('ls_phone_bridge:server:registerApp', function(payload)
    local src = source
    if type(payload) ~= 'table' then
        return
    end

    local ok, err = PhoneLink.ValidateApp(payload)
    if not ok then
        PhoneLink.LogError(err)
        return
    end

    if Apps[payload.key] then
        PhoneLink.LogError(('duplicate app key: %s'):format(payload.key))
        return
    end

    storeApp(payload)

    if not PhoneLink.ShouldUseFallback() then
        pushAppToServerAdapters(Apps[payload.key])
    end
end)

RegisterNetEvent('ls_phone_bridge:server:removeApp', function(appKey)
    if type(appKey) ~= 'string' or appKey == '' then
        return
    end

    if not Apps[appKey] then
        return
    end

    Apps[appKey] = nil
    removeAppFromServerAdapters(appKey)
end)

AddEventHandler('onResourceStop', function(resourceName)
    for key, app in pairs(Apps) do
        if app.owner == resourceName then
            Apps[key] = nil
            removeAppFromServerAdapters(key)
        end
    end
    refreshClientTargets()
end)

AddEventHandler('onResourceStart', function(resourceName)
    local adapter = PhoneLink.GetAdapterByResource(resourceName)
    if not adapter or not adapter.server then
        return
    end
    if not PhoneLink.IsAdapterTargeted(adapter) then
        return
    end

    SetTimeout(PhoneLink.REGISTER_DELAY, function()
        PhoneLinkServerAdapters.PushAll(adapter, Apps)
        refreshClientTargets()
    end)
end)

AddEventHandler('onResourceStop', function(resourceName)
    local adapter = PhoneLink.GetAdapterByResource(resourceName)
    if not adapter or not adapter.server then
        return
    end
    PhoneLinkServerAdapters.RemoveAll(adapter, Apps)
    refreshClientTargets()
end)

CreateThread(function()
    Wait(500)
    refreshServerAdapters()
end)
