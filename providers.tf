terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

provider "google" {
  project = local.project_id
  region  = local.region

  # Optional: Override the project used for billing and quota purposes. This is useful if you want to use a different project for billing than the one where resources are created.
  user_project_override   = true
  billing_project         = local.project_id
}
