
output "vpc_id" {
  description = "CloudNexus VPC ID"
  value       = aws_vpc.cloudnexus_vpc.id
}

output "public_subnet_id" {
  description = "CloudNexus public subnet ID"
  value       = aws_subnet.cloudnexus_public_subnet.id
}

output "internet_gateway_id" {
  description = "CloudNexus Internet Gateway ID"
  value       = aws_internet_gateway.cloudnexus_igw.id
}

output "security_group_id" {
  description = "CloudNexus Security Group ID"
  value       = aws_security_group.cloudnexus_sg.id
}

output "public_route_table_id" {
  description = "CloudNexus public route table ID"
  value       = aws_route_table.cloudnexus_public_rt.id
}
