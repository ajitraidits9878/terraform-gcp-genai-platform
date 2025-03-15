terraform {
  required_version = ">= 1.5"

  # cloud {
  #   organization = "[Org Name]"

  #   workspaces {
  #     name = "[workspace-name]"
  #   }
  # }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.8"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }
}
