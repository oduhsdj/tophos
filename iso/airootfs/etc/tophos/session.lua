-- Bu dosya yalnızca canlı ISO'da bulunur.
-- Hyprland oturumu açıldığında TophOS kurulum karşılamasını başlatır.
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/local/bin/tophos-welcome")
end)
