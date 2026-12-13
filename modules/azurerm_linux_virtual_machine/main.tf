locals {
  vm_keys = toset(nonsensitive(keys(var.linux_virtual_machines)))
}

data "azurerm_subnet" "vm_subnet" {
  for_each             = local.vm_keys
  name                 = var.linux_virtual_machines[each.key].subnet_name
  virtual_network_name = var.linux_virtual_machines[each.key].virtual_network_name
  resource_group_name  = var.linux_virtual_machines[each.key].subnet_resource_group_name
}

resource "azurerm_network_security_group" "vm_nsg" {
  for_each            = local.vm_keys
  name                = "${var.linux_virtual_machines[each.key].name}-nsg"
  location            = var.linux_virtual_machines[each.key].location
  resource_group_name = var.linux_virtual_machines[each.key].resource_group_name
}

resource "azurerm_network_security_rule" "allow_ssh" {
  for_each                    = local.vm_keys
  name                        = "allow-ssh"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.linux_virtual_machines[each.key].ssh_source_address_prefix
  destination_address_prefix  = "*"
  resource_group_name         = var.linux_virtual_machines[each.key].resource_group_name
  network_security_group_name = azurerm_network_security_group.vm_nsg[each.key].name
}

resource "azurerm_public_ip" "vm_pip" {
  for_each            = local.vm_keys
  name                = "${var.linux_virtual_machines[each.key].name}-pip"
  location            = var.linux_virtual_machines[each.key].location
  resource_group_name = var.linux_virtual_machines[each.key].resource_group_name
  allocation_method   = var.linux_virtual_machines[each.key].public_ip_allocation_method
  sku                 = "Standard"
}

resource "azurerm_network_interface" "vm_nic" {
  for_each            = local.vm_keys
  name                = "${var.linux_virtual_machines[each.key].name}-nic"
  location            = var.linux_virtual_machines[each.key].location
  resource_group_name = var.linux_virtual_machines[each.key].resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.vm_subnet[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "vm_nic_nsg" {
  for_each                  = local.vm_keys
  network_interface_id      = azurerm_network_interface.vm_nic[each.key].id
  network_security_group_id = azurerm_network_security_group.vm_nsg[each.key].id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each                        = local.vm_keys
  name                            = var.linux_virtual_machines[each.key].name
  computer_name                   = var.linux_virtual_machines[each.key].name
  resource_group_name             = var.linux_virtual_machines[each.key].resource_group_name
  location                        = var.linux_virtual_machines[each.key].location
  size                            = var.linux_virtual_machines[each.key].size
  admin_username                  = var.linux_virtual_machines[each.key].admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.vm_nic[each.key].id]

  depends_on = [
    azurerm_network_interface_security_group_association.vm_nic_nsg
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
