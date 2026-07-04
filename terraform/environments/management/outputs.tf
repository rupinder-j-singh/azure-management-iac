# ============================================================
# Management Environment — Outputs
# ============================================================

output "resource_group_name" {
  description = "Management resource group name"
  value       = azurerm_resource_group.management.name
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  value       = azurerm_log_analytics_workspace.central.id
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace name"
  value       = azurerm_log_analytics_workspace.central.name
}