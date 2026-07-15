
# 1. Creación de la cuenta de servicio
resource "google_service_account" "artifact_registry_attestor" {
  account_id   = "artifact-registry-attestor"
  display_name = "Artifact Registry push and image attestation service account"
}

# 2. Roles a nivel de PROYECTO (Container Analysis sí soporta nivel de proyecto)
resource "google_project_iam_member" "container_analysis_roles" {
  for_each = toset([
    "roles/containeranalysis.notes.attacher",     # Usada para adjuntar atestaciones a la nota de Container Analysis.
    "roles/containeranalysis.occurrences.editor", # Usada para crear ocurrencias de Container Analysis asociadas a la nota.
    "roles/binaryauthorization.attestorsViewer",  # Usada para verificar atestaciones de Binary Authorization.
  ])

  project = local.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

resource "google_kms_crypto_key_iam_member" "kms_signer" {
  crypto_key_id = google_kms_crypto_key.crypto_key.id
  role          = "roles/cloudkms.signerVerifier"
  member        = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}

# 3. ROLES PARA VER ATTESTACIONES DE IMAGEN (Image Attestation) EN EL REGISTRO DE ARTEFACTOS

resource "google_project_iam_member" "container_analysis_viewer_roles" {
  for_each = toset([
    "roles/containeranalysis.notes.occurrences.viewer"
  ])

  project = local.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.artifact_registry_attestor.email}"
}