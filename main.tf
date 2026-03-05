resource "random_pet" "rg_name" { prefix = var.resource_group_name_prefix }

resource "azurerm_resource_group" "rg" {
  name     = random_pet.rg_name.id
  location = var.resource_group_location
}

# VNet, Subnet, Public IP, NSG (SSH rule priority 1001), NIC, Storage for diagnostics...

resource "azurerm_linux_virtual_machine" "example" {
  name                = "myVM"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_DS1_v2"
  network_interface_ids = [azurerm_network_interface.example.id]  # Reference prior NIC

  admin_username = var.username
  # Add admin_ssh_key block with public key

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.example.primary_blob_endpoint
  }
}
