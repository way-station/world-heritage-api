# State lives in HCP Terraform (#732). The workspace uses the Local execution
# mode: plan and apply run on your machine or in CI, and HCP Terraform only
# stores the state, keeps its previous versions and locks it during a run.
terraform {
  cloud {
    organization = "way-station"

    workspaces {
      name = "worldheritage-api-prod"
    }
  }
}
