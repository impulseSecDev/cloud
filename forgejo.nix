{ config, ... }:

{
  sops.secrets.forgejo_secret_key = { };
  sops.secrets.forgejo_internal_token = { };
  sops.secrets.forgejo_lfs_jwt_secret = { };
  sops.secrets.forgejo_oauth2_jwt_secret = { };

  sops.templates."forgejo.env" = {
    content = ''
      FORGEJO__security__SECRET_KEY=${config.sops.placeholder.forgejo_secret_key}
      FORGEJO__security__INTERNAL_TOKEN=${config.sops.placeholder.forgejo_internal_token}
      FORGEJO__server__LFS_JWT_SECRET=${config.sops.placeholder.forgejo_lfs_jwt_secret}
      FORGEJO__oauth2__JWT_SECRET=${config.sops.placeholder.forgejo_oauth2_jwt_secret}
    '';
    mode = "0400";
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/forgejo 0750 1000 1000 -"
  ];

  virtualisation.oci-containers = {
    backend = "docker";

    containers.forgejo = {
      image = "codeberg.org/forgejo/forgejo:15-rootless";
      autoStart = true;
      user = "1000:1000";

      environmentFiles = [
        config.sops.templates."forgejo.env".path
      ];

      environment = {
        TZ = config.time.timeZone;

        FORGEJO__server__DOMAIN = "git.mesh.loranjennings.com";
        FORGEJO__server__ROOT_URL = "https://git.mesh.loranjennings.com";
        FORGEJO__server__HTTP_ADDR = "127.3.0.1";
        FORGEJO__server__HTTP_PORT = "3000";

        FORGEJO__server__START_SSH_SERVER = "true";
        FORGEJO__server__SSH_DOMAIN = "my-node.tailnet.ts.net";
        FORGEJO__server__SSH_PORT = "2222";
        FORGEJO__server__SSH_LISTEN_PORT = "2222";

        FORGEJO__server__OFFLINE_MODE = "true";

        FORGEJO__database__DB_TYPE = "sqlite3";

        FORGEJO__security__INSTALL_LOCK = "true";

        FORGEJO__service__DISABLE_REGISTRATION = "false";
        FORGEJO__service__REQUIRE_SIGNIN_VIEW = "true";

        FORGEJO__session__COOKIE_SECURE = "true";

        FORGEJO__mailer__ENABLED = "false";
      };

      volumes = [
        "/var/lib/forgejo:/var/lib/gitea"
        "/etc/localtime:/etc/localtime:ro"
      ];

      ports = [
        "127.0.0.2:3000:3000"
        "100.x.y.z:2222:2222"
      ];
    };
  };
}
