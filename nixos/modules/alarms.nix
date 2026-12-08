{ config, pkgs, ... }:
let
  # Need a better way instead of killing all vlc instances
  clockScript = pkgs.writeShellApplication {
    name = "clockScript";
    runtimeInputs = with pkgs; [
      vlc
      procps
      coreutils
      wireplumber
    ];
    checkPhase = '''';
    text = ''
      export XDG_RUNTIME_DIR="/run/user/$(id -u taham)"
      export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"

      # For some reason these two statements are causing the program to break here?
      # pgrep -f 'vlc' -a
      # pkill -f 'vlc'
      wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
      wpctl set-volume @DEFAULT_AUDIO_SINK@ 1.4

      as_seconds() {
        local seconds=$1
        echo "$seconds"
      }

      as_minutes() {
        local x=$1
        echo $((x*60))
      }

      rings=0
      max_rings=3
      ring_length=$(as_minutes 5)
      snooze_between_rings_seconds=$(as_minutes 5)
      stopper_file_path=/tmp/stop-ringing
      check_stopper_after=$(as_seconds 3)
      not_first_run=false

      while [[ $rings -lt $max_rings ]]; do
        echo Ringing...
        cvlc --quiet --loop --audio ~/audios/morning-alarm.mp3 &
        if [ "$not_first_run" = true ]; then
          sleep "$snooze_between_rings_seconds"
          not_first_run=true
        fi
        for t in $(seq 0 "$check_stopper_after" "$ring_length"); do
          sleep "$check_stopper_after"
          echo Check file...
          if [[ -e $stopper_file_path ]]; then 
            echo File Found! Breaking...
            rm $stopper_file_path
            rings=$max_rings
            break; 
          fi
        done
        echo "Killing it"
        pkill -f 'morning-alarm.mp3'
        (( rings++ ))
      done
    '';
  };
in
{
  systemd.services.morning-alarm = {
    script = "${clockScript}/bin/clockScript";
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
      OnCalendar = "01:00:00"; # Runs every day at 3:00 AM
      Unit = "morning-alarm.service";
      # Persistent = true;             # Run immediately if the system was off at 3 AM
    };
  };

  systemd.timers.test = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      # DayOfWeek Year-Month-Day Hour:Minute:Second
      OnCalendar = "08:51:00"; # Runs every day at 3:00 AM
      Unit = "morning-alarm.service";
      # Persistent = true;             # Run immediately if the system was off at 3 AM
    };
  };

}
