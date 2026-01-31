locals {
  # Безопасная загрузка публичного ключа с раскрытием ~
  ssh_public_key = file(pathexpand("~/.ssh/id_rsa.pub"))
}
