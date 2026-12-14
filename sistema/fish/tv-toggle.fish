function tv-toggle --description "Enciende o apaga el TV"
    if kscreen-doctor -o | grep -A1 "HDMI-A-1" | grep -q "enabled"
        tv-off
    else
        tv-on
    end
end
