function tv-on --description "Enciende el TV a la derecha del KTC"
    kscreen-doctor output.HDMI-A-1.enable output.HDMI-A-1.mode.3840x2160@60 output.HDMI-A-1.scale.1.8 output.DP-3.position.0,0 output.HDMI-A-1.position.2560,0 output.DP-3.priority.1
end
