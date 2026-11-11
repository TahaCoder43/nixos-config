{ config, pkgs, ... }:
let
  # Need a better way instead of killing all vlc instances
  clockScript = ''
    export XDG_RUNTIME_DIR="/run/user/$(id -u taham)"
    export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"

    ${pkgs.procps}/bin/pkill -f 'vlc'
    ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
    ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 1.2

    ${pkgs.vlc}/bin/cvlc --quiet --loop --audio ~/audios/morning-alarm.mp3 &

    sleep 180
    ${pkgs.procps}/bin/pkill -f 'morning-alarm.mp3'
  '';
in
{
  systemd.services.morning-alarm = {
    script = clockScript;
    serviceConfig = {
      Type = "oneshot";
      User = "taham";
      RemainAfterExit = true; # Prevents the service from automatically starting on rebuild
    };
  };

  systemd.timers.morning-alarm = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      # DayOfWeek Year-Month-Day Hour:Minute:Second
      OnCalendar = "03:00:00"; # Runs every day at 3:00 AM
      Unit = "morning-alarm.service";
      # Persistent = true;             # Run immediately if the system was off at 3 AM
    };
  };

}
