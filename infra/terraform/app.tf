# The Koyeb app that holds the API service (see INVENTORY.md).
# The name is ForceNew in the provider: changing it would delete and recreate the app.
resource "koyeb_app" "api" {
  name = "changing-cynde"
}

# Brings the existing app under Terraform without recreating it (#735).
# Import blocks are idempotent, so this can stay after the import.
import {
  to = koyeb_app.api
  id = "190a64e9-336e-49e1-9665-f36fb9ff2e0b"
}
