resource_groups = {
  qa = {
    name     = "rg-nextops-qa"
    location = "japaneast"
  }
}

virtual_networks = {
  qa = {
    name                = "vnet-nextops-qa"
    address_space       = ["10.20.0.0/16"]
    location            = "japaneast"
    resource_group_name = "rg-nextops-qa"
  }
}

subnets = {
  qa = {
    name                 = "snet-nextops-qa"
    resource_group_name  = "rg-nextops-qa"
    virtual_network_name = "vnet-nextops-qa"
    address_prefixes     = ["10.20.1.0/24"]
  }
}

linux_virtual_machines = {
  qa = {
    name                        = "vm-nextops-qa"
    resource_group_name         = "rg-nextops-qa"
    location                    = "japaneast"
    size                        = "Standard_D2s_v5"
    admin_username              = "azureuser"
    subnet_name                 = "snet-nextops-qa"
    virtual_network_name        = "vnet-nextops-qa"
    subnet_resource_group_name  = "rg-nextops-qa"
    public_ip_allocation_method = "Static"
    # Azure assigns this static Public IP; see the linux_vm_public_ips output.
    # Set your client public IP/CIDR for SSH access, not the VM's Public IP.
    ssh_source_address_prefix = "203.0.113.10/32"
  }
}

# Set TF_VAR_admin_password in your shell or CI environment; do not store it here.
