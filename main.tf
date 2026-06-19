resource "azurerm_resource_group" "rg" {
  for_each = var.rgs

  name     = each.value.name
  location = each.value.location
}

resource "azurerm_virtual_network" "vnets" {
  for_each = var.vnets

  name                = each.value.vnet_name
  location            = azurerm_resource_group.rg[each.value.rg_key].location
  resource_group_name = azurerm_resource_group.rg[each.value.rg_key].name
  address_space       = each.value.address_space
}


resource "azurerm_subnet" "subnet" {
  for_each = var.subnets

  name                 = each.value.subnet_name
  resource_group_name  = azurerm_resource_group.rg[each.value.rg_key].name
  virtual_network_name = azurerm_virtual_network.vnets[each.value.vnet_key].name
  address_prefixes     = each.value.ap

}


resource "azurerm_network_security_group" "nsg" {
  for_each = var.nsgs

  name                = each.value.name
  resource_group_name = azurerm_resource_group.rg[each.value.rg_key].name
  location            = azurerm_resource_group.rg[each.value.rg_key].location

  security_rule {
    name                       = each.value.security_rule.name
    priority                   = each.value.security_rule.priority
    direction                  = each.value.security_rule.direction
    access                     = each.value.security_rule.access
    protocol                   = each.value.security_rule.protocol
    source_port_range          = each.value.security_rule.source_port_range
    destination_port_ranges    = each.value.security_rule.destination_port_ranges
    source_address_prefix      = each.value.security_rule.source_address_prefix
    destination_address_prefix = each.value.security_rule.destination_address_prefix
  }
}

resource "azurerm_public_ip" "ipconfig" {
  for_each = var.ipconfigs

  name                = each.value.name
  resource_group_name = azurerm_resource_group.rg[each.value.rg_key].name
  location            = azurerm_resource_group.rg[each.value.rg_key].location
  allocation_method   = each.value.allocation_method
  sku                 = each.value.sku
}


resource "azurerm_network_interface" "nic" {
  for_each = var.nics

  name                = each.value.name
  location            = azurerm_resource_group.rg[each.value.rg_key].location
  resource_group_name = azurerm_resource_group.rg[each.value.rg_key].name
  

  ip_configuration {
    name                          = each.value.ip_name
    subnet_id                     = azurerm_subnet.subnet[each.value.subnet_key].id
    private_ip_address_allocation = each.value.private_ip_address_allocation
    # public_ip_address_id = azurerm_public_ip.ipconfig["ipconfig2"].name
  }
}

resource "azurerm_network_interface_security_group_association" "nicnsgasscn" {
  for_each = var.nic_nsg_asscn

  network_interface_id      = azurerm_network_interface.nic[each.value.nic_key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.value.nsg_key].id

  depends_on = [
    azurerm_network_interface.nic,
  azurerm_network_security_group.nsg]

}

resource "azurerm_bastion_host" "bsn" {
  for_each = var.bsns

  name                = each.value.name
  location            = azurerm_resource_group.rg[each.value.rg_key].location
  resource_group_name = azurerm_resource_group.rg[each.value.rg_key].name
  sku                 = each.value.sku

  ip_configuration {
    name                 = each.value.ip_configuration.name
    subnet_id            = azurerm_subnet.subnet[each.value.ip_configuration.subnet_key].id
    public_ip_address_id = azurerm_public_ip.ipconfig["ipconfig2"].id
  }

  depends_on = [azurerm_public_ip.ipconfig]
}


resource "azurerm_lb" "lb" {
  for_each = var.LoadBalancer

  name                = each.value.name
  resource_group_name = azurerm_resource_group.rg[each.value.rg_key].name
  location            = azurerm_resource_group.rg[each.value.rg_key].location

  frontend_ip_configuration {
    name = each.value.frontend_ip_configuration.name
    public_ip_address_id = azurerm_public_ip.ipconfig[each.value.frontend_ip_configuration.public_ip_address_id].id
  }
}

resource "azurerm_lb_backend_address_pool" "bpool" {
  for_each = var.lb_backend

  loadbalancer_id = azurerm_lb.lb[each.value.lb_key].id
  name            = each.value.name

}

resource "azurerm_lb_rule" "lbr" {
  for_each = var.lbrule

  loadbalancer_id                = azurerm_lb.lb[each.value.loadbalancer_key].id
  name                           = each.value.name
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name = each.value.frontend_ip_configuration_name
  probe_id = azurerm_lb_probe.hp[each.value.health_probe_key].id
   backend_address_pool_ids = [azurerm_lb_backend_address_pool.bpool[each.value.backend_pool_key].id
  ]
    
}

resource "azurerm_lb_probe" "hp" {
  for_each = var.lbhealthprobe

  loadbalancer_id = azurerm_lb.lb[each.value.loadbalancer_key].id
  name            = each.value.name
  port            = each.value.port
  protocol        = each.value.protocol
  
}

resource "azurerm_network_interface_backend_address_pool_association" "nicbpascn" {
  for_each = var.nicbpascn

  network_interface_id    = azurerm_network_interface.nic[each.value.nic_key].id
  ip_configuration_name   = each.value.ip_configuration_name
  backend_address_pool_id = azurerm_lb_backend_address_pool.bpool[each.value.backend_address_pool_key].id

  
}




resource "azurerm_virtual_machine" "vml2" {
  for_each = var.vm_linux

  name                  = each.value.vm_name
  resource_group_name   = azurerm_resource_group.rg[each.value.rg_key].name
  location              = azurerm_resource_group.rg[each.value.rg_key].location
  network_interface_ids = [azurerm_network_interface.nic[each.value.to_be_attach_nic_id_key].id]
  vm_size               = each.value.vm_size

  storage_image_reference {
    publisher = each.value.storage_image_reference.publisher
    offer     = each.value.storage_image_reference.offer
    sku       = each.value.storage_image_reference.sku
    version   = each.value.storage_image_reference.version
  }

  storage_os_disk {
    name              = each.value.storage_os_disk.name
    caching           = each.value.storage_os_disk.caching
    create_option     = each.value.storage_os_disk.create_option
    managed_disk_type = each.value.storage_os_disk.managed_disk_type
  }
  os_profile {
    computer_name  = each.value.os_profile.computer_name
    admin_username = each.value.os_profile.admin_username
    admin_password = each.value.os_profile.admin_password
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
}




