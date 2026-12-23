terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
  subscription_id                 = var.subscription_id
}

resource "azurerm_resource_group" "agent" {
  name     = "rg-assignment6-jenkins-agent"
  location = var.location
}

resource "azurerm_virtual_network" "agent" {
  name                = "vnet-assignment6"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.agent.name
}

resource "azurerm_subnet" "agent" {
  name                 = "subnet-agent"
  resource_group_name  = azurerm_resource_group.agent.name
  virtual_network_name = azurerm_virtual_network.agent.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "agent" {
  name                = "pip-assignment6-agent"
  location            = var.location
  resource_group_name = azurerm_resource_group.agent.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "agent" {
  name                = "nic-assignment6-agent"
  location            = var.location
  resource_group_name = azurerm_resource_group.agent.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.agent.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.agent.id
  }
}

resource "azurerm_linux_virtual_machine" "agent" {
  name                = "vm-assignment6-agent"
  resource_group_name = azurerm_resource_group.agent.name
  location            = var.location
  size                = "Standard_B2ats_v2"
  admin_username      = "jenkinsadmin"

  network_interface_ids = [
    azurerm_network_interface.agent.id
  ]

  admin_ssh_key {
    username   = "jenkinsadmin"
    public_key = file("${path.module}/assignment6_jenkins_agent.pub")
  }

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

output "agent_public_ip" {
  value = azurerm_public_ip.agent.ip_address
}
resource "azurerm_network_security_group" "agent" {
  name                = "nsg-assignment6-agent"
  location            = var.location
  resource_group_name = azurerm_resource_group.agent.name

  security_rule {
    name                       = "Allow-SSH-From-My-IP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "${var.admin_source_ip}/32"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface_security_group_association" "agent" {
  network_interface_id      = azurerm_network_interface.agent.id
  network_security_group_id = azurerm_network_security_group.agent.id
}