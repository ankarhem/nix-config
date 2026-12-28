{ config, pkgs, ... }:
let
  devSecret = config.sops.secrets."artstore/dev_db_password".path;
  prodSecret = config.sops.secrets."artstore/prod_db_password".path;
in
{
  sops.secrets = {
    "artstore/dev_db_password" = {
      owner = "postgres";
    };
    "artstore/prod_db_password" = {
      owner = "postgres";
    };
  };

  services.postgresql = {
    ensureDatabases = [
      "artstore_dev"
      "artstore_prod"
    ];
    ensureUsers = [
      {
        name = "artstore_dev";
        ensureDBOwnership = true;
        ensureClauses.login = true;
      }
      {
        name = "artstore_prod";
        ensureDBOwnership = true;
        ensureClauses.login = true;
      }
    ];
  };

  # ensureUsers only creates the roles; apply their sops-held passwords after
  # postgresql-setup has created them. Runs again whenever postgresql-setup does.
  systemd.services.postgresql-setup.serviceConfig.ExecStartPost = [
    (pkgs.writeShellScript "artstore-postgres-passwords" ''
      set -euo pipefail
      export ARTSTORE_DEV_DB_PASSWORD="$(<${devSecret})"
      export ARTSTORE_PROD_DB_PASSWORD="$(<${prodSecret})"
      psql -v ON_ERROR_STOP=1 -d postgres <<'SQL'
      \getenv dev_pw ARTSTORE_DEV_DB_PASSWORD
      ALTER ROLE artstore_dev WITH PASSWORD :'dev_pw';
      \getenv prod_pw ARTSTORE_PROD_DB_PASSWORD
      ALTER ROLE artstore_prod WITH PASSWORD :'prod_pw';
      SQL
    '')
  ];
}
