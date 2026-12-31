terraform {
  required_version = "~> 1.17"

  required_providers {
    koyeb = {
      source = "koyeb/koyeb"
      # The provider is still 0.x: minor releases may break, so pin the minor version.
      version = "~> 0.2.0"
    }
  }
}
