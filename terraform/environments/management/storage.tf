# ============================================================
# Diagnostics Storage Account
# ============================================================

resource "azurerm_storage_account" "diagnostics" {
  name                            = "strs${var.entity}diaguksp01"
  resource_group_name             = azurerm_resource_group.management.name
  location                        = azurerm_resource_group.management.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 7
    }
  }

  tags = merge(var.tags, {
    application = "management"
  })
}