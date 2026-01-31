resource "yandex_vpc_network" "develop" {
  name = var.vpc_name
}

data "yandex_compute_image" "ubuntu_22" {
  family = "ubuntu-2204-lts"
}

resource "yandex_vpc_subnet" "develop" {
  name           = var.vpc_name
  zone           = var.default_zone
  network_id     = yandex_vpc_network.develop.id
  v4_cidr_blocks = var.default_cidr
}