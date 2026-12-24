{ config, pkgs, ... }: {
  services.nextcloud = {
    enable = true;
    package = pkgs.nextcloud35;
    https = true;
    hostName = "drive.mesh.loranjennings.com";
    database.createLocally = true;
    config = {
      dbtype = "pgsql";
    };
    settings = {
      maintenance_window_start = 1;
      default_phone_region = "US";
      log_type = "systemd";
      serverid = 0;
      trusted_domains = [
         "172.17.0.1" #onlyoffice container
      ];
    };
  };
}
