
rgs = {

  rg1 = {
    name     = "rg-801"
    location = "westus"
  }

}


vnets = {
  vnet1 = {
    vnet_name     = "vnet-801"
    rg_key        = "rg1"
    address_space = ["10.132.0.0/16"]
  }

}

subnets = {

  subnet1 = {
    subnet_name = "subnet_801"
    rg_key      = "rg1"
    vnet_key    = "vnet1"
    ap          = ["10.132.1.0/24"]
  }

     subnet2 = {
      subnet_name = "AzureBastionSubnet"
      rg_key      = "rg1"
      vnet_key    = "vnet1"
      ap          = ["10.132.2.0/26"]
    }
}



nsgs = {
  nsg1 = {
    name   = "NSG-801"
    rg_key = "rg1"

    security_rule = {
      name                       = "SSHAndHTTP-801"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_ranges    = ["22", "80", "3389"]
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }

  nsg2 = {
    name   = "NSG-802"
    rg_key = "rg1"

    security_rule = {
      name                       = "SSHAndHTTP-802"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_ranges    = ["22", "80", "3389"]
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }

}

nics = {
  nic1 = {
    name                          = "nic-801"
    rg_key                        = "rg1"
    ip_name                       = "ip-801"
    subnet_key                    = "subnet1"
    private_ip_address_allocation = "Dynamic"
    #  pip_key = "ipconfig1"

  }

  nic2 = {
    name                          = "nic-802"
    rg_key                        = "rg1"
    ip_name                       = "ip-802"
    subnet_key                    = "subnet1"
    private_ip_address_allocation = "Dynamic"
    # pip_key = "ipconfig2"


  }
}

ipconfigs = {

  ipconfig1 = {
    name              = "PublicIPAddress"
    rg_key            = "rg1"
    allocation_method = "Static"
    sku               = "Standard"
  }

  ipconfig2 = {
    name              = "bastion-pip"
    rg_key            = "rg1"
    allocation_method = "Static"
    sku               = "Standard"
  }
}
nic_nsg_asscn = {
  nicnsgasscn1 = {

    nic_key = "nic1"
    nsg_key = "nsg1"
  }

  nicnsgasscn2 = {

    nic_key = "nic2"
    nsg_key = "nsg2"
  }
}

 bsns = {
    bsn1 = {
      name                = "bsn-801"
       rg_key            = "rg1"
      sku                 = "Standard"

      ip_configuration = {
        name          = "bastion-pip"
        subnet_key    = "subnet2"
        public_ip_key = "ipconfig2"

      }
    }
  }

  LoadBalancer = {
  lb1 = {
    name   = "LoadBalancer"
    rg_key = "rg1"

    frontend_ip_configuration = {
      name                 = "PublicIPAddress"
      public_ip_address_id = "ipconfig1"
    }
  }
}

lb_backend = {
  lb_backend1 = {
    lb_key = "lb1"
    name   = "BackEndAddressPool"
    
  }
}

lbrule = {
  lbr1 = {
    loadbalancer_key               = "lb1"
    name                           = "LBRule"
    protocol                       = "Tcp"
    frontend_port                  = 80
    backend_port                   = 80
    frontend_ip_configuration_name = "PublicIPAddress"
   health_probe_key = "lbhb"
    backend_pool_key = "lb_backend1"
  }
}

lbhealthprobe = {
  lbhb = {
    loadbalancer_key = "lb1"
    name             = "ssh-running-probe"
    port             = 80
    protocol         = "Tcp"

  }
}

nicbpascn = {
  nicbp1 ={
    nic_key = "nic1"    
  ip_configuration_name   = "ip-801"
  backend_address_pool_key = "lb_backend1"
}

 nic2 = {
    nic_key                  = "nic2"
    ip_configuration_name    = "ip-802"
    backend_address_pool_key = "lb_backend1"
  }
}


vm_linux = {
  vm_linux1 = {
    vm_name                 = "VM-Linux-1"
    rg_key                  = "rg1"
    to_be_attach_nic_id_key = "nic1"
    vm_size                 = "Standard_D2s_v3"

    storage_image_reference = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts"
      version   = "latest"
    }


    storage_os_disk = {
      name              = "osdisk-801"
      caching           = "ReadWrite"
      create_option     = "FromImage"
      managed_disk_type = "Standard_LRS"
    }

    os_profile = {
      computer_name  = "Frontend-Ubuntu"
      admin_username = "devopsadmin"
      admin_password = "Devops@12345"
    }
  }

vm_linux2 = {
    vm_name                 = "VM-Linux-2"
    rg_key                  = "rg1"
    to_be_attach_nic_id_key = "nic2"
    vm_size                 = "Standard_D2s_v3"

    storage_image_reference = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts"
      version   = "latest"
    }


    storage_os_disk = {
      name              = "osdisk-802"
      caching           = "ReadWrite"
      create_option     = "FromImage"
      managed_disk_type = "Standard_LRS"
    }

    os_profile = {
      computer_name  = "Frontend-Ubuntu"
      admin_username = "devopsadmin"
      admin_password = "Devops@12345"
    }
  }
}




