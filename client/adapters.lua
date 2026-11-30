PhoneLinkClientAdapters = PhoneLinkClientAdapters or {}

local function safeCall(label, fn)
    local ok, err = pcall(fn)
    if not ok then
        PhoneLink.LogError(('%s failed: %s'):format(label, tostring(err)))
        return false
    end
    return true
end

-- RoadPhone app ids allow letters, digits, _ and - only.
local function roadphoneAppId(appKey)
    return (appKey:gsub('[^%w_%-]', '_'))
end

function PhoneLinkClientAdapters.Add(adapter, app)
    local bridgeResource = GetCurrentResourceName()
    local uiUrl = PhoneLink.BuildEmbedBridgeUrl(app.ui, adapter.host, bridgeResource)
    local metadata = app.metadata or {}

    if adapter.configKey == 'yseries' then
        local icons = PhoneLink.Metadata(app, 'yseries_icons', {})
        return safeCall('yseries AddCustomApp', function()
            exports.yseries:AddCustomApp({
                key = app.key,
                name = app.name,
                defaultApp = PhoneLink.Metadata(app, 'defaultApp', false),
                ui = uiUrl,
                icon = {
                    yos = icons.yos or app.icon,
                    humanoid = icons.humanoid or app.icon,
                },
            })
        end)
    end

    if adapter.configKey == 'lb_phone' then
        return safeCall('lb-phone AddCustomApp', function()
            exports['lb-phone']:AddCustomApp({
                identifier = app.key,
                name = app.name,
                description = PhoneLink.Metadata(app, 'description', ''),
                defaultApp = PhoneLink.Metadata(app, 'defaultApp', false),
                developer = PhoneLink.Metadata(app, 'developer', 'Lith.store'),
                ui = uiUrl,
                icon = app.icon,
                size = PhoneLink.Metadata(app, 'size', 77710),
            })
        end)
    end

    if adapter.configKey == 'lb_tablet' then
        return safeCall('lb-tablet AddCustomApp', function()
            exports['lb-tablet']:AddCustomApp({
                identifier = app.key,
                name = app.name,
                description = PhoneLink.Metadata(app, 'description', ''),
                defaultApp = PhoneLink.Metadata(app, 'defaultApp', false),
                developer = PhoneLink.Metadata(app, 'developer', 'Lith.store'),
                ui = uiUrl,
                icon = app.icon,
                size = PhoneLink.Metadata(app, 'size', 77710),
            })
        end)
    end

    if adapter.configKey == 'qs_smartphone_pro' then
        return safeCall('qs-smartphone-pro addCustomApp', function()
            exports['qs-smartphone-pro']:addCustomApp({
                app = app.key,
                label = app.name,
                description = PhoneLink.Metadata(app, 'description', ''),
                defaultApp = PhoneLink.Metadata(app, 'defaultApp', false),
                creator = PhoneLink.Metadata(app, 'developer', 'Lith.store'),
                category = PhoneLink.Metadata(app, 'category', 'tech'),
                isGame = PhoneLink.Metadata(app, 'isGame', false),
                age = PhoneLink.Metadata(app, 'age', '3+'),
                timeout = PhoneLink.Metadata(app, 'timeout', 5000),
                job = PhoneLink.Metadata(app, 'job', false),
                blockedJobs = PhoneLink.Metadata(app, 'blockedJobs', {}),
                ui = uiUrl,
                icon = app.icon,
                extraDescription = PhoneLink.Metadata(app, 'extraDescription', {}),
            })
        end)
    end

    if adapter.configKey == 'codem_phone' then
        return safeCall('codem-phone AddCustomApp', function()
            exports['codem-phone']:AddCustomApp({
                identifier = app.key,
                name = app.name,
                icon = app.icon,
                ui = uiUrl,
                description = PhoneLink.Metadata(app, 'description', ''),
                defaultApp = PhoneLink.Metadata(app, 'defaultApp', false),
                notification = PhoneLink.Metadata(app, 'notification', true),
                addAppStore = PhoneLink.Metadata(app, 'addAppStore', false),
                onOpen = function() end,
                onClose = function() end,
            })
        end)
    end

    if adapter.configKey == 'mov_phone' then
        return safeCall('17mov_Phone AddApplication', function()
            exports['17mov_Phone']:AddApplication({
                name = app.key,
                label = app.name,
                ui = uiUrl,
                icon = app.icon,
                iconBackground = PhoneLink.Metadata(app, 'iconBackground', '#4448A3'),
                default = PhoneLink.Metadata(app, 'default', false),
                preInstalled = PhoneLink.Metadata(app, 'preInstalled', false),
                resourceName = app.owner,
                rating = PhoneLink.Metadata(app, 'rating', 4.6),
                job = PhoneLink.Metadata(app, 'job', nil),
            })
        end)
    end

    if adapter.configKey == 'roadphone' then
        return safeCall('roadphone AddCustomApp', function()
            local ok, reason = exports['roadphone']:AddCustomApp({
                id = roadphoneAppId(app.key),
                name = app.name,
                url = uiUrl,
                icon = app.icon,
                darkIcon = PhoneLink.Metadata(app, 'darkIcon', nil),
                default = PhoneLink.Metadata(app, 'defaultApp', false),
                category = PhoneLink.Metadata(app, 'isGame', false) and 'games' or 'apps',
                darkmode = PhoneLink.Metadata(app, 'darkmode', true),
                allowJobs = PhoneLink.Metadata(app, 'allowedJobs', {}),
                disallowJobs = PhoneLink.Metadata(app, 'blockedJobs', {}),
                description = PhoneLink.Metadata(app, 'description', ''),
                developer = PhoneLink.Metadata(app, 'developer', 'Lith.store'),
            })
            if not ok then
                error(reason or 'rejected', 0)
            end
        end)
    end

    return false
end

function PhoneLinkClientAdapters.Remove(adapter, appKey, owner)
    if adapter.configKey == 'yseries' then
        return safeCall('yseries RemoveCustomApp', function()
            exports.yseries:RemoveCustomApp(appKey)
        end)
    end

    if adapter.configKey == 'lb_phone' then
        return safeCall('lb-phone RemoveCustomApp', function()
            exports['lb-phone']:RemoveCustomApp(appKey)
        end)
    end

    if adapter.configKey == 'lb_tablet' then
        return safeCall('lb-tablet RemoveCustomApp', function()
            exports['lb-tablet']:RemoveCustomApp(appKey)
        end)
    end

    if adapter.configKey == 'qs_smartphone_pro' then
        return safeCall('qs-smartphone-pro removeCustomApp', function()
            exports['qs-smartphone-pro']:removeCustomApp(appKey)
        end)
    end

    if adapter.configKey == 'codem_phone' then
        return safeCall('codem-phone RemoveCustomApp', function()
            exports['codem-phone']:RemoveCustomApp(appKey)
        end)
    end

    if adapter.configKey == 'mov_phone' then
        return safeCall('17mov_Phone RemoveApplication', function()
            exports['17mov_Phone']:RemoveApplication({
                name = appKey,
                resourceName = owner or '',
            })
        end)
    end

    if adapter.configKey == 'roadphone' then
        return safeCall('roadphone RemoveCustomApp', function()
            exports['roadphone']:RemoveCustomApp(roadphoneAppId(appKey))
        end)
    end

    return false
end

function PhoneLinkClientAdapters.RemoveAll(adapter, appsByKey)
    for key, app in pairs(appsByKey) do
        PhoneLinkClientAdapters.Remove(adapter, key, app.owner)
    end
end

function PhoneLinkClientAdapters.PushAll(adapter, appsByKey)
    for _, app in pairs(appsByKey) do
        PhoneLinkClientAdapters.Add(adapter, app)
    end
end
