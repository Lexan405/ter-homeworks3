resource "yandex_compute_instance" "db" {
  for_each = { for vm in var.each_vm : vm.vm_name => vm }

  name        = each.value.vm_name
  zone        = var.default_zone
  folder_id   = var.folder_id

  resources {
    cores  = each.value.cpu
    memory = each.value.ram
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_22.id
      size     = each.value.disk_volume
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
}
