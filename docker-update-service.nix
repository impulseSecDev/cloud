{ config, pkgs, lib, ... }:

let
  pullScript = pkgs.writeShellScript "container-update" ''
    export PATH=${pkgs.docker}/bin:$PATH
    # Pull all floating-tag images (skip digest-pinned and local-only)
    docker images --format '{{"{{"}}.Repository{{"}}"}}:{{"{{"}}.Tag{{"}}"}}' \
      | grep -vE '@|<none>' | xargs -r docker pull
    # Restart every oci-container unit
    for unit in $(systemctl list-units 'docker-*.service' --plain --no-legend | awk '{print $1}'); do
      systemctl restart "$unit"
    done
  '';
in
{
  systemd.services.container-auto-update = {
    description = "Pull floating container images and restart oci-containers";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pullScript;
    };
  };

  systemd.timers.container-auto-update = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "Mon *-*-* 04:00:00";  # Mondays at 4am
      RandomizedDelaySec = "15m";
      Persistent = true;
    };
  };
}
