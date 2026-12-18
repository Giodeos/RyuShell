#!/usr/bin/env fish
# Uso: sudo ryu-sddm-fondo.fish <ryu-panel|ryu-centro> <imagen o video>
set tema $argv[1]
set src $argv[2]
set d /usr/share/sddm/themes/$tema
set c $d/Themes/astronaut.conf
if not test -f "$c"; or not test -f "$src"
    echo "Uso: sudo ryu-sddm-fondo.fish <ryu-panel|ryu-centro> <imagen o video>"
    exit 1
end
set ext (path extension "$src" | string lower)
mkdir -p $d/Backgrounds
switch $ext
    case .mp4 .mkv .webm .mov .avi
        ffmpeg -y -loglevel error -i "$src" -vf "scale=-2:min(1080\,ih),fps=30" -an -c:v libx264 -preset veryfast -crf 24 -pix_fmt yuv420p -movflags +faststart $d/Backgrounds/ryu-fondo.mp4
        ffmpeg -y -loglevel error -ss 1 -i "$src" -frames:v 1 -vf "scale=-2:min(1440\,ih)" $d/Backgrounds/ryu-fondo.png
        set bg Backgrounds/ryu-fondo.mp4
    case .png .jpg .jpeg .webp
        ffmpeg -y -loglevel error -i "$src" -frames:v 1 -vf "scale=-2:min(1440\,ih)" $d/Backgrounds/ryu-fondo.png
        set bg Backgrounds/ryu-fondo.png
    case "*"
        echo "Formato no soportado: $ext"
        exit 1
end
sed -i -e "s|^Background=.*|Background=\"$bg\"|" -e "s|^BackgroundPlaceholder=.*|BackgroundPlaceholder=\"Backgrounds/ryu-fondo.png\"|" $c
$d/ryu-accent.fish
echo "Fondo aplicado en $tema: $bg"
