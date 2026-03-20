output "vm_ids" {
  description = "Lista de IDs de las VMs de microservicios"
  value       = azurerm_linux_virtual_machine.ms_vm[*].id
}

output "vm_private_ips" {
  description = "Lista de IPs privadas de las VMs de microservicios"
  value       = azurerm_network_interface.ms_nic[*].private_ip_address
}
