terraform {
  required_version = ">= 1.11"

  required_providers {
    mws = {
      source  = "mws-cloud/mws"
      version = ">= 0.0.30"
    }
  }
}

provider "mws" {
  endpoint                            = var.mws_endpoint
  mws_token                           = var.mws_token
  project                             = var.project
  service_account_authorized_key_path = var.service_account_authorized_key_path
  zone                                = var.zone
}
