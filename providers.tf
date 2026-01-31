terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
    local = {
      source  = "hashicorp/local"
      version = "~>2.4"
    }
  }
  required_version = "~>1.12.0"
}

provider "yandex" {
  service_account_key_file = var.service_account_key_file
#  token     = var.token
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.default_zone
}

provider "local" {
  # Провайдер для создания локальных файлов (например, Ansible inventory)
}