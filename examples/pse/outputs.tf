locals {
  # SSH key information for generated key
  ssh_key_info_generated = <<-EOT

    SSH Key: A new SSH key pair was generated and saved locally as ${var.name_prefix}-key-${random_string.suffix.result}.pem

    To SSH to Service Edge instances, use:
    ssh -i ${var.name_prefix}-key-${random_string.suffix.result}.pem admin@<PSE_PRIVATE_IP>
  EOT

  # SSH key information for BYO key
  ssh_key_info_byo = <<-EOT

    SSH Key: Using your own SSH public key from: ${var.ssh_public_key_file_path}
    Note: Use your corresponding private key file for SSH access.

    To SSH to Service Edge instances, use:
    ssh -i <path-to-your-private-key> admin@<PSE_PRIVATE_IP>
  EOT

  # Common information block
  common_info = <<-EOT

    VPC:
    ${module.network.vpc_id}

    All PSE AZs:
    ${join("\n", distinct(module.pse_vm.availability_zone))}

    All PSE Instance IDs:
    ${join("\n", module.pse_vm.id)}

    All PSE Private IPs:
    ${join("\n", module.pse_vm.private_ip)}

    All PSE Elastic IP IDs (if EIPs created):
    ${join("\n", module.pse_vm.eip_id)}

    All PSE Public IPs (if EIPs created):
    ${join("\n", module.pse_vm.eip_public_ip)}

    All NAT GW IPs (if no EIPs created):
    ${join("\n", module.network.nat_gateway_ips)}

    All PSE IAM Role ARNs:
    ${join("\n", module.pse_iam.iam_instance_profile_arn)}
  EOT

  # Select the appropriate SSH key info based on byo_ssh_key
  testbedconfig = "${var.byo_ssh_key ? local.ssh_key_info_byo : local.ssh_key_info_generated}${local.common_info}"
}

output "testbedconfig" {
  description = "AWS Testbed results"
  value       = local.testbedconfig
}


resource "local_file" "testbed" {
  content  = local.testbedconfig
  filename = "../testbed.txt"
}
