resource "yandex_compute_instance" "web" {
  count = 2

  # Имена: web-1 и web-2 (НЕ web-0 и web-1)
  name        = "web-${count.index + 1}"
  zone        = var.default_zone
  folder_id   = var.folder_id

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_22.id
      size     = 10
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    security_group_ids = [yandex_vpc_security_group.example.id]
    nat                = true
    
  }

  metadata = {
    ssh-keys = "ubuntu:${local.ssh_public_key}"
    user-data = yamlencode({
      package_update = true
      package_upgrade = true
    })
  }

  platform_id = "standard-v2"

  # Критически важно: ВМ веб-серверов создаются ПОСЛЕ ВМ БД
  depends_on = [yandex_compute_instance.db]
}
