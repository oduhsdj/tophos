-- ┌─────────────────────────────────────────────────────────────┐
-- │  TophOS — ekran ayarları                                    │
-- │  Kurulum sihirbazı ve `tophos-display-apply` bu dosyayı     │
-- │  yazar. Elle de düzenleyebilirsin.                          │
-- └─────────────────────────────────────────────────────────────┘
--
-- mode   : "preferred" (otomatik), "highrr", "1920x1080", "2560x1440" ...
-- scale  : "auto" veya sayısal metin: "1", "1.25", "1.5", "2"
-- cursor : imleç boyutu (piksel)
--
-- Not: Hyprland Lua API'sinde mode ve scale metin (string) olmalıdır.

local display = {
    mode   = "preferred",
    scale  = "auto",
    cursor = 24,
}

hl.monitor({
    output   = "",
    mode     = display.mode,
    position = "auto",
    scale    = display.scale,
})

return display
