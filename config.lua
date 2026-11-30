Config = {}

-- automatic: register on every running supported phone
-- specific: lb_phone | lb_tablet | yseries | qs_smartphone_pro | codem_phone | mov_phone | roadphone | gksphone | high_phone
Config.phone = {
    phone = 'automatic',
    fallback = {
        command = 'phone',
        keybind = 'M',
        register_keybind = true,
    },
}
