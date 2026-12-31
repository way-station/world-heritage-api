# The API service on Koyeb, built from the production Dockerfile (#642).
#
# It is created by Terraform instead of imported: provider 0.2.0 does not read
# app_name or definition back from Koyeb, and both force replacement, so an
# import always plans a destroy and recreate (koyeb/terraform-provider-koyeb#80).
#
# For the same reason Terraform cannot see changes made in the Koyeb console to
# anything inside definition: `plan` stays clean. Change the settings here only.
#
# Plain environment variables are below (#737), then the secret ones (#738).
# Secret values live only in Koyeb Secrets; Terraform refers to them by name.
resource "koyeb_service" "api" {
  app_name = koyeb_app.api.name

  definition {
    name       = "world-heritage-api"
    type       = "WEB"
    regions    = ["was"]
    skip_cache = true

    # Plain values only: no secret may be written here (#737). Kept sorted by key.
    env {
      key   = "ALGOLIA_APP_ID"
      value = "12FL7W2GKL"
    }

    env {
      key   = "ALGOLIA_INDEX"
      value = "world_heritages"
    }

    env {
      key   = "APP_DEBUG"
      value = "false"
    }

    env {
      key   = "APP_ENV"
      value = "production"
    }

    # The app's *.koyeb.app domain, which stays with the imported app.
    env {
      key   = "APP_URL"
      value = "https://changing-cynde-matthew-dev-9721bc8a.koyeb.app"
    }

    env {
      key   = "DB_CONNECTION"
      value = "pgsql"
    }

    # Neon PostgreSQL (#795). Host, user and password are Koyeb Secrets below.
    env {
      key   = "DB_DATABASE"
      value = "neondb"
    }

    env {
      key   = "DB_PORT"
      value = "5432"
    }

    # Neon only accepts TLS; require makes a plain connection fail instead of falling back.
    env {
      key   = "DB_SSLMODE"
      value = "require"
    }

    # Origin of the GitHub Pages frontend: the CORS allowed origin and Sanctum's stateful domain.
    # An origin has no path, so /world-heritage-frontend/ is left out.
    env {
      key   = "FRONTEND_URL"
      value = "https://way-station.github.io"
    }

    # Koyeb collects the container's stderr.
    env {
      key   = "LOG_CHANNEL"
      value = "stderr"
    }

    # The production image's nginx listens on $PORT; it must match ports and routes above.
    env {
      key   = "PORT"
      value = "8000"
    }

    env {
      key   = "SESSION_DRIVER"
      value = "cookie"
    }

    # Secret references only: the value is set in Koyeb (Settings > Secrets), never here (#738).
    # Kept sorted by key.
    env {
      key    = "ALGOLIA_ADMIN_KEY"
      secret = "api-algolia-admin-key"
    }

    env {
      key    = "ALGOLIA_SEARCH_KEY"
      secret = "api-algolia-search-key"
    }

    env {
      key    = "ALGOLIA_WRITE_KEY"
      secret = "api-algolia-write-key"
    }

    env {
      key    = "APP_KEY"
      secret = "api-app-key"
    }

    env {
      key    = "DB_HOST"
      secret = "api-db-host"
    }

    env {
      key    = "DB_PASSWORD"
      secret = "api-db-password"
    }

    env {
      key    = "DB_USERNAME"
      secret = "api-db-username"
    }

    # Free instance that scales to zero when idle. The provider has no setting
    # for the sleep delay, so Koyeb's default applies.
    instance_types {
      type   = "free"
      scopes = ["region:was"]
    }

    scalings {
      min    = 0
      max    = 1
      scopes = ["region:was"]
    }

    # The image listens on $PORT, which #737 sets to this port.
    ports {
      port     = 8000
      protocol = "http"
    }

    routes {
      path = "/"
      port = 8000
    }

    # The image answers GET /healthz without touching the database.
    health_checks {
      grace_period  = 5
      interval      = 30
      timeout       = 5
      restart_limit = 3
      http {
        port = 8000
        path = "/healthz"
      }
    }

    git {
      repository        = "github.com/way-station/world-heritage-api"
      branch            = "main"
      no_deploy_on_push = false

      # Built from the repository root: the Dockerfile copies src/ and environment/.
      dockerfile {
        dockerfile = "environment/production/docker/Dockerfile"
      }
    }
  }
}
