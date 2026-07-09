resource "google_project_service" "binary_authorization" {
  project = local.project_id
  service = "binaryauthorization.googleapis.com"
}

resource "google_project_service" "container_analysis" {
  project = local.project_id
  service = "containeranalysis.googleapis.com"
}

resource "google_project_service" "container" {
  project = local.project_id
  service = "container.googleapis.com"
}

resource "google_project_service" "cloudkms" {
  project = local.project_id
  service = "cloudkms.googleapis.com"
}