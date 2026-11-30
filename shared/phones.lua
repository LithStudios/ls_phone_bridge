PhoneLink = PhoneLink or {}

PhoneLink.AUTOMATIC = 'automatic'
PhoneLink.REGISTER_DELAY = 1000
PhoneLink.FALLBACK_HOST = 'ls_phone_bridge'

PhoneLink.Phones = {
    yseries = {
        configKey = 'yseries',
        resource = 'yseries',
        host = nil,
        server = false,
    },
    lb_phone = {
        configKey = 'lb_phone',
        resource = 'lb-phone',
        host = nil,
        server = false,
    },
    lb_tablet = {
        configKey = 'lb_tablet',
        resource = 'lb-tablet',
        host = 'lb-tablet',
        server = false,
    },
    qs_smartphone_pro = {
        configKey = 'qs_smartphone_pro',
        resource = 'qs-smartphone-pro',
        host = nil,
        server = false,
    },
    codem_phone = {
        configKey = 'codem_phone',
        resource = 'codem-phone',
        host = nil,
        server = false,
    },
    mov_phone = {
        configKey = 'mov_phone',
        resource = '17mov_Phone',
        host = nil,
        server = false,
    },
    roadphone = {
        configKey = 'roadphone',
        resource = 'roadphone',
        host = 'roadphone',
        server = false,
    },
    gksphone = {
        configKey = 'gksphone',
        resource = 'gksphone',
        host = nil,
        server = true,
    },
    high_phone = {
        configKey = 'high_phone',
        resource = 'high-phone',
        host = nil,
        server = true,
    },
}

PhoneLink.PhonesByResource = {}
for _, phone in pairs(PhoneLink.Phones) do
    PhoneLink.PhonesByResource[phone.resource] = phone
end
