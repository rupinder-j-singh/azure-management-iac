# ============================================================
# Management Resource Group
# ============================================================

resource "azurerm_resource_group" "management" {
  name     = "rg-${var.entity}-mgmt-${var.location_code}-${var.environment}-001"
  location = var.location

  tags = merge(var.tags, {
    application = "management"
  })
}

# ============================================================
# Central Log Analytics Workspace
# ============================================================

resource "azurerm_log_analytics_workspace" "central" {
  name                = "log-${var.entity}-central-${var.location_code}-${var.environment}-001"
  location            = azurerm_resource_group.management.location
  resource_group_name = azurerm_resource_group.management.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = merge(var.tags, {
    application = "management"
  })
}

# ============================================================
# Data Collection Endpoint — modern ingestion point
# ============================================================

resource "azurerm_monitor_data_collection_endpoint" "central" {
  name                = "dce-rs-central-uks-p-001"
  resource_group_name = azurerm_resource_group.management.name
  location            = azurerm_resource_group.management.location
  kind                = "Windows"

  tags = merge(var.tags, {
    application = "management"
  })
}

# ============================================================
# Data Collection Rule — Windows VMs
# ============================================================

resource "azurerm_monitor_data_collection_rule" "windows" {
  name                        = "dcr-rs-windows-uks-a-001"
  resource_group_name         = azurerm_resource_group.management.name
  location                    = azurerm_resource_group.management.location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.central.id

  destinations {
    log_analytics {
      workspace_resource_id = azurerm_log_analytics_workspace.central.id
      name                  = "central-workspace"
    }
  }

  data_flow {
    streams      = ["Microsoft-Event", "Microsoft-Perf"]
    destinations = ["central-workspace"]
  }

  data_sources {
    windows_event_log {
      streams        = ["Microsoft-Event"]
      x_path_queries = [
        "Application!*[System[(Level=1 or Level=2 or Level=3)]]",
        "System!*[System[(Level=1 or Level=2 or Level=3)]]",
        "Security!*[System[(band(Keywords,13510798882111488))]]"
      ]
      name = "windows-events"
    }

    performance_counter {
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Memory\\% Committed Bytes In Use",
        "\\LogicalDisk(_Total)\\% Disk Time",
        "\\Network Interface(*)\\Bytes Total/sec"
      ]
      name = "performance-counters"
    }
  }

  tags = merge(var.tags, {
    application = "management"
  })
}