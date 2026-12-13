variable "linux_virtual_machines" {

  type      = map(any)
  sensitive = true
}

variable "admin_password" {
  type      = string
  sensitive = true
}
