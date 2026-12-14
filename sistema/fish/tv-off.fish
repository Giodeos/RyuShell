function tv-off --description "Apaga el TV y deja solo el KTC"
    kscreen-doctor output.HDMI-A-1.disable output.DP-3.position.0,0 output.DP-3.priority.1
end
