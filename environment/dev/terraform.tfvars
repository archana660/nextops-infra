resource_groups = {
  dev = {
    name     = "rg-nextops-dev"
    location = "japaneast"
  }
}

virtual_networks = {
  dev = {
    name                = "vnet-nextops-dev"
    address_space       = ["10.10.0.0/16"]
    location            = "japaneast"
    resource_group_name = "rg-nextops-dev"
  }
}

subnets = {
  dev = {
    name                 = "snet-nextops-dev"
    resource_group_name  = "rg-nextops-dev"
    virtual_network_name = "vnet-nextops-dev"
    address_prefixes     = ["10.10.1.0/24"]
  }
}

linux_virtual_machines = {
  dev = {
    name                        = "vm-nextops-dev"
    resource_group_name         = "rg-nextops-dev"
    location                    = "japaneast"
    size                        = "Standard_D2s_v5"
    admin_username              = "azureuser"
    subnet_name                 = "snet-nextops-dev"
    virtual_network_name        = "vnet-nextops-dev"
    subnet_resource_group_name  = "rg-nextops-dev"
    public_ip_allocation_method = "Static"
    # Azure assigns this static Public IP; see the linux_vm_public_ips output.
    # Set your client public IP/CIDR for SSH access, not the VM's Public IP.
    ssh_source_address_prefix = "203.0.113.10/32"
  }
}

# Set TF_VAR_admin_password in your shell or CI environment; do not store it here.

