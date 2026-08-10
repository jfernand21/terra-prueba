# Binary Authorization Policy and Attestor for CIBUILD
resource "google_binary_authorization_policy" "binary_auth_test_policy" {
  project = google_binary_authorization_attestor.attestor-cibuild.project

  description = "Política de autorización binaria de prueba para validar attestaciones del attestor definido en binaryAuth."

  default_admission_rule {
    evaluation_mode         = "REQUIRE_ATTESTATION"
    enforcement_mode        = "ENFORCED_BLOCK_AND_AUDIT_LOG"
    require_attestations_by = [google_binary_authorization_attestor.attestor-cibuild.name]
  }
}


resource "google_binary_authorization_attestor" "attestor-cibuild" {
  name = "cibuild-attestor"
  attestation_authority_note {
    note_reference = google_container_analysis_note.note.name
    public_keys {
      id = data.google_kms_crypto_key_version.crypto_key.id
      pkix_public_key {
        public_key_pem      = data.google_kms_crypto_key_version.crypto_key.public_key[0].pem
        signature_algorithm = data.google_kms_crypto_key_version.crypto_key.public_key[0].algorithm
      }
    }
  }
  description = "CIBUILD Binary Authorization Attestor"
}

data "google_kms_crypto_key_version" "crypto_key" {
  crypto_key = google_kms_crypto_key.crypto_key.id
}

resource "google_container_analysis_note" "note" {
  project = local.project_id
  name    = "cibuild"
  attestation_authority {
    hint {
      human_readable_name = "CIBUILD Binary Authorization"
    }
  }
}

resource "google_kms_crypto_key" "crypto_key" {
  name     = "cibuild-key"
  key_ring = google_kms_key_ring.keyring.id
  purpose  = "ASYMMETRIC_SIGN"
  version_template {
    algorithm = "RSA_SIGN_PKCS1_2048_SHA256"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_kms_key_ring" "keyring" {
  name     = "cicd-keyring"
  location = local.region
}