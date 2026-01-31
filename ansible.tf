# Подготовка структурированных данных для шаблона
locals {
  # Группа webservers: 2 ВМ из count (web-1, web-2)
  webservers = [
    for idx, vm in yandex_compute_instance.web : {
      name = vm.name
      ip   = vm.network_interface[0].nat_ip_address
      fqdn = vm.fqdn  
    }
  ]

  # Группа databases: 2 ВМ из for_each (main, replica)
  databases = [
    for name, vm in yandex_compute_instance.db : {
      name = vm.name
      ip   = vm.network_interface[0].nat_ip_address
      fqdn = vm.fqdn  
    }
  ]

  # Группа storage: 1 ВМ
  storage = [
    {
      name = yandex_compute_instance.storage.name
      ip   = yandex_compute_instance.storage.network_interface[0].nat_ip_address
      fqdn = yandex_compute_instance.storage.fqdn  
    }
  ]
}

# Генерация inventory-файла через шаблонизацию
resource "local_file" "ansible_inventory" {
  content = templatefile(
    "${path.module}/inventory.tmpl",
    {
      webservers = local.webservers
      databases  = local.databases
      storage    = local.storage
    }
  )

  filename = "${path.module}/inventory"
}
