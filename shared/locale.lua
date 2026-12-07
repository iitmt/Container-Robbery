function L(key, ...)
    local pack = Locales[Config.Locale] or Locales['en']
    local str = pack[key] or Locales['en'][key] or key
    if select('#', ...) > 0 then
        return str:format(...)
    end
    return str
end
