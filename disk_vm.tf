# Создание 3 одинаковых дисков по 1 ГБ
resource "yandex_compute_disk" "additional" {
  count = 3

  name        = "disk-${count.index + 1}"
  zone        = var.default_zone
  folder_id   = var.folder_id
  size        = 1                    
  type        = "network-hdd"        
  description = "Дополнительный диск ${count.index + 1} для ВМ storage"
}

# ВМ "storage" с подключением всех 3 дисков через dynamic блок
resource "yandex_compute_instance" "storage" {
  name        = "storage"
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

  # Динамическое подключение дополнительных дисков
  dynamic "secondary_disk" {
    for_each = yandex_compute_disk.additional

    content {
      disk_id = secondary_disk.value.id
      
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
      # Автоматическое монтирование дисков при первом запуске
      runcmd = [
        "sleep 10",
        "for disk in /dev/disk/by-id/virtio-*; do if [ -b \"$disk\" ] && ! mountpoint -q /mnt; then mkdir -p /mnt/disk-$(basename $disk | cut -c8-9) && mkfs.ext4 $disk && mount $disk /mnt/disk-$(basename $disk | cut -c8-9); fi; done"
      ]
    })
  }

  platform_id = "standard-v2"

  # Гарантируем создание дисков ДО ВМ
  depends_on = [yandex_compute_disk.additional]
}
