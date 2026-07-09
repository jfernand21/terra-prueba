/*
resource "google_service_account" "artifact_registry_attestor" {
  account_id   = "artifact-registry-attestor"
  display_name = "Artifact Registry push and image attestation service account"
}


resource "google_project_iam_member" "attestor_viewer" {
  project = local.project_id
  role    = "roles/binaryauthorization.attestorViewer"
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

# Permiso necesario para adjuntar la atestación a la nota de Container Analysis
resource "google_project_iam_member" "containeranalysis_attacher" {
  project = local.project_id
  role    = "roles/containeranalysis.notes.attacher"
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

resource "google_project_iam_member" "containeranalysis_ocurrences_editor" {
  project = local.project_id
  role    = "roles/containeranalysis.occurrences.editor"
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

resource "google_kms_crypto_key_iam_member" "kms_signer" {
  crypto_key_id = "${google_kms_crypto_key.crypto_key.id}"
  role          = "roles/cloudkms.signerVerifier"
  member        = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}
*/


# 1. Creación de la cuenta de servicio
resource "google_service_account" "artifact_registry_attestor" {
  account_id   = "artifact-registry-attestor"
  display_name = "Artifact Registry push and image attestation service account"
}

# 2. Roles a nivel de PROYECTO (Container Analysis sí soporta nivel de proyecto)
resource "google_project_iam_member" "container_analysis_roles" {
  for_each = toset([
    "roles/containeranalysis.notes.attacher",           # Usada para adjuntar atestaciones a la nota de Container Analysis.
    "roles/containeranalysis.occurrences.editor",       # Usada para crear ocurrencias de Container Analysis asociadas a la nota.
    "roles/containeranalysis.notes.viewer",             # Usada para ver la nota de Container Analysis.
    "roles/containeranalysis.notes.occurrences.viewer"  # Usada para ver las ocurrencias de Container Analysis asociadas a la nota.
  ])

  project = local.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

# Rol a nivel de PROYECTO
resource "google_project_iam_member" "attestor_viewer_project" {
  project = local.project_id
  role    = "roles/binaryauthorization.viewer"
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

resource "google_kms_crypto_key_iam_member" "kms_signer" {
  crypto_key_id = "${google_kms_crypto_key.crypto_key.id}"
  role          = "roles/cloudkms.signerVerifier"
  member        = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}