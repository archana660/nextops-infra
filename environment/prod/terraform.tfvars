resource_groups = {
  prod = {
    name     = "rg-nextops-prod"
    location = "japaneast"
  }
}

virtual_networks = {
  prod = {
    name                = "vnet-nextops-prod"
    address_space       = ["10.30.0.0/16"]
    location            = "japaneast"
    resource_group_name = "rg-nextops-prod"
  }
}

subnets = {
  prod = {
    name                 = "snet-nextops-prod"
    resource_group_name  = "rg-nextops-prod"
    virtual_network_name = "vnet-nextops-prod"
    address_prefixes     = ["10.30.1.0/24"]
  }
}

linux_virtual_machines = {
  prod = {
    name                        = "vm-nextops-prod"
    resource_group_name         = "rg-nextops-prod"
    location                    = "japaneast"
    size                        = "Standard_D2s_v5"
    admin_username              = "azureuser"
    subnet_name                 = "snet-nextops-prod"
    virtual_network_name        = "vnet-nextops-prod"
    subnet_resource_group_name  = "rg-nextops-prod"
    public_ip_allocation_method = "Static"
    # Azure assigns this static Public IP; see the linux_vm_public_ips output.
    # Set your client public IP/CIDR for SSH access, not the VM's Public IP.
    ssh_source_address_prefix = "203.0.113.10/32"
  }
}

# Set TF_VAR_admin_password in your shell or CI environment; do not store it here.
