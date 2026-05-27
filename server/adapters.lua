PhoneLinkServerAdapters = PhoneLinkServerAdapters or {}

local function safeCall(label, fn)
    local ok, err = pcall(fn)
    if not ok then
        PhoneLink.LogError(('%s failed: %s'):format(label, tostring(err)))
        return false
    end
    return true
end

local function buildLabelLangs(app)
    local labelLangs = PhoneLink.Metadata(app, 'label_langs', nil)
    if type(labelLangs) == 'table' then
        return labelLangs
    end

    return {
        af = app.name,
        ar = app.name,
        cs = app.name,
        de = app.name,
        en = app.name,
        es = app.name,
        fr = app.name,
        id = app.name,
        nl = app.name,
        ['pt-PT'] = app.name,
        ro = app.name,
        sv = app.name,
        th = app.name,
        tr = app.name,
        uk = app.name,
        ['zh-TW'] = app.name,
    }
end

function PhoneLinkServerAdapters.Add(adapter, app)
    local uiUrl = PhoneLink.BuildEmbedBridgeUrl(app.ui, adapter.host, 'ls_phone_bridge')

    if adapter.configKey == 'gksphone' then
        return safeCall('gksphone AddCustomApp', function()
            exports['gksphone']:AddCustomApp({
                name = app.key,
                icons = app.icon,
                categori = PhoneLink.Metadata(app, 'category', 'mix'),
                appurl = uiUrl,
                url = '/customapp',
                blockedjobs = PhoneLink.Metadata(app, 'blockedJobs', {}),
                allowjob = PhoneLink.Metadata(app, 'allowedJobs', {}),
                signal = PhoneLink.Metadata(app, 'signal', false),
                show = PhoneLink.Metadata(app, 'show', true),
                labelLangs = buildLabelLangs(app),
            })
        end)
    end

    if adapter.configKey == 'high_phone' then
        local locale = PhoneLink.Metadata(app, 'locale', {})
        if type(locale) ~= 'table' or not locale.en then
            locale = {
                en = {
                    label = app.name,
                    description = PhoneLink.Metadata(app, 'description', ''),
                },
            }
        end

        return safeCall('high-phone addApplication', function()
            exports['high-phone']:addApplication(app.key, {
                developer = PhoneLink.Metadata(app, 'developer', 'Lith.store'),
                preAdded = PhoneLink.Metadata(app, 'preAdded', false),
                removable = PhoneLink.Metadata(app, 'removable', true),
                inAppStore = PhoneLink.Metadata(app, 'inAppStore', true),
                size = PhoneLink.Metadata(app, 'size', 77.71),
                preview = PhoneLink.Metadata(app, 'preview', {}),
                icon = {
                    imageUrl = app.icon,
                    background = PhoneLink.Metadata(app, 'iconBackground', '#0E0F0E'),
                },
                externalUrl = uiUrl,
            }, locale)
        end)
    end

    return false
end

function PhoneLinkServerAdapters.Remove(adapter, appKey)
    if adapter.configKey == 'gksphone' then
        return true
    end

    if adapter.configKey == 'high_phone' then
        return true
    end

    return false
end

function PhoneLinkServerAdapters.PushAll(adapter, appsByKey)
    for _, app in pairs(appsByKey) do
        PhoneLinkServerAdapters.Add(adapter, app)
    end
end

function PhoneLinkServerAdapters.RemoveAll(adapter, appsByKey)
    for key in pairs(appsByKey) do
        PhoneLinkServerAdapters.Remove(adapter, key)
    end
end
