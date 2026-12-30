# The API service on Koyeb, built from the production Dockerfile (#642).
#
# It is created by Terraform instead of imported: provider 0.2.0 does not read
# app_name or definition back from Koyeb, and both force replacement, so an
# import always plans a destroy and recreate (koyeb/terraform-provider-koyeb#80).
#
# For the same reason Terraform cannot see changes made in the Koyeb console to
# anything inside definition: `plan` stays clean. Change the settings here only.
#
# Environment variables are added in #737 (plain values) and #738 (Secrets).
resource "koyeb_service" "api" {
  app_name = koyeb_app.api.name

  definition {
    name       = "world-heritage-api"
    type       = "WEB"
    regions    = ["was"]
    skip_cache = true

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
