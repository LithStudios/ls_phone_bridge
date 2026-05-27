PhoneLink = PhoneLink or {}

local function isNonEmptyString(value)
    return type(value) == 'string' and value ~= ''
end

function PhoneLink.LogError(message)
    print(('[^1ls_phone_bridge^7] %s'):format(message))
end

function PhoneLink.LogWarn(message)
    print(('[^3ls_phone_bridge^7] %s'):format(message))
end

function PhoneLink.ValidateApp(data)
    if type(data) ~= 'table' then
        return false, 'app must be a table'
    end
    if not isNonEmptyString(data.key) then
        return false, 'key is required'
    end
    if not isNonEmptyString(data.name) then
        return false, 'name is required'
    end
    if not isNonEmptyString(data.icon) then
        return false, 'icon is required'
    end
    if not isNonEmptyString(data.ui) then
        return false, 'ui is required'
    end
    if data.metadata ~= nil and type(data.metadata) ~= 'table' then
        return false, 'metadata must be a table when provided'
    end
    return true
end

function PhoneLink.AppendQueryParam(url, key, value)
    local separator = string.find(url, '?', 1, true) and '&' or '?'
    return ('%s%s%s=%s'):format(url, separator, key, value)
end

function PhoneLink.UrlEncode(value)
    if not isNonEmptyString(value) then
        return ''
    end

    return value:gsub('([^%w%-%.%_%~])', function(char)
        return ('%%%02X'):format(string.byte(char))
    end)
end

function PhoneLink.BuildEmbedBridgeUrl(baseUi, hostParam, bridgeResource)
    local target = PhoneLink.BuildEmbeddedUrl(baseUi, hostParam)
    local bridgeBase = ('https://cfx-nui-%s/html/embed-bridge.html'):format(bridgeResource or 'ls_phone_bridge')
    return PhoneLink.AppendQueryParam(bridgeBase, 'target', PhoneLink.UrlEncode(target))
end

function PhoneLink.Build17MovBridgeUrl(baseUi, hostParam, bridgeResource)
    return PhoneLink.BuildEmbedBridgeUrl(baseUi, hostParam, bridgeResource)
end

function PhoneLink.BuildEmbeddedUrl(baseUi, hostParam)
    if not isNonEmptyString(baseUi) then
        return baseUi
    end

    local url = baseUi
    if not string.find(url, 'phone_mode=', 1, true) then
        url = PhoneLink.AppendQueryParam(url, 'phone_mode', '1')
    end
    if isNonEmptyString(hostParam) and not string.find(url, 'phone_host=', 1, true) then
        url = PhoneLink.AppendQueryParam(url, 'phone_host', hostParam)
    end
    return url
end

function PhoneLink.GetConfiguredPhoneMode()
    local mode = Config.phone and Config.phone.phone or PhoneLink.AUTOMATIC
    if mode == PhoneLink.AUTOMATIC then
        return PhoneLink.AUTOMATIC
    end
    if PhoneLink.Phones[mode] then
        return mode
    end
    PhoneLink.LogWarn(('Unknown Config.phone.phone value "%s", falling back to automatic'):format(tostring(mode)))
    return PhoneLink.AUTOMATIC
end

function PhoneLink.GetAdapter(configKey)
    return PhoneLink.Phones[configKey]
end

function PhoneLink.GetAdapterByResource(resourceName)
    return PhoneLink.PhonesByResource[resourceName]
end

function PhoneLink.IsPhoneResourceRunning(adapter)
    return GetResourceState(adapter.resource) == 'started'
end

function PhoneLink.IsAdapterTargeted(adapter)
    local mode = PhoneLink.GetConfiguredPhoneMode()
    if mode == PhoneLink.AUTOMATIC then
        return true
    end
    return adapter.configKey == mode
end

function PhoneLink.GetActiveAdapters()
    local active = {}
    local mode = PhoneLink.GetConfiguredPhoneMode()

    if mode == PhoneLink.AUTOMATIC then
        for _, adapter in pairs(PhoneLink.Phones) do
            if PhoneLink.IsPhoneResourceRunning(adapter) then
                active[#active + 1] = adapter
            end
        end
        return active
    end

    local adapter = PhoneLink.Phones[mode]
    if adapter and PhoneLink.IsPhoneResourceRunning(adapter) then
        active[1] = adapter
    end
    return active
end

function PhoneLink.ShouldUseFallback()
    return #PhoneLink.GetActiveAdapters() == 0
end

function PhoneLink.WarnMisconfiguredPhones()
    local mode = PhoneLink.GetConfiguredPhoneMode()
    if mode == PhoneLink.AUTOMATIC then
        return
    end

    for _, adapter in pairs(PhoneLink.Phones) do
        if adapter.configKey ~= mode and PhoneLink.IsPhoneResourceRunning(adapter) then
            PhoneLink.LogWarn(('Configured phone is "%s" but "%s" (%s) is running'):format(
                mode,
                adapter.configKey,
                adapter.resource
            ))
        end
    end
end

function PhoneLink.Metadata(app, key, default)
    local metadata = app.metadata
    if type(metadata) ~= 'table' then
        return default
    end
    local value = metadata[key]
    if value == nil then
        return default
    end
    return value
end

function PhoneLink.BuildAppPayload(app)
    return {
        key = app.key,
        name = app.name,
        icon = app.icon,
        ui = app.ui,
        metadata = app.metadata or {},
        owner = app.owner,
    }
end

function PhoneLink.BuildFallbackAppsList(appsByKey, bridgeResource)
    local apps = {}
    for _, app in pairs(appsByKey) do
        apps[#apps + 1] = {
            key = app.key,
            name = app.name,
            icon = app.icon,
            ui = PhoneLink.BuildEmbedBridgeUrl(app.ui, PhoneLink.FALLBACK_HOST, bridgeResource),
        }
    end
    table.sort(apps, function(a, b)
        return a.name:lower() < b.name:lower()
    end)
    return apps
end
