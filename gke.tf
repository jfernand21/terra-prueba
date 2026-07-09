resource "google_container_cluster" "gkr" {
  name     = "np-gke-cluster"
  location = local.region

  remove_default_node_pool = true
  initial_node_count       = 1

  binary_authorization {
    evaluation_mode = "PROJECT_SINGLETON_POLICY_ENFORCE"
  }

  lifecycle {
    prevent_destroy = true
  }
}