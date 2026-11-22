# output "vpc_id" {
#   description = "VPC ID."
#   value       = aws_vpc.this.id
# }

# output "vpc_cidr_block" {
#   description = "VPC IPv4 CIDR."
#   value       = aws_vpc.this.cidr_block
# }

# output "private_subnet_ids" {
#   description = "Private subnet IDs"
#   value       = [for subnet in aws_subnet.private : subnet.id]
# }

# output "private_route_table_id" {
#   description = "Route table shared by the private subnets."
#   value       = aws_route_table.private.id
# }

# output "endpoint_security_group_id" {
#   description = "Security group on the interface endpoints."
#   value       = aws_security_group.endpoints.id
# }

# output "interface_endpoint_ids" {
#   description = "Interface endpoint IDs."
#   value       = { for service, endpoint in aws_vpc_endpoint.interface : service => endpoint.id }
# }

# output "private_zone_id" {
#   description = "Private hosted zone ID."
#   value       = aws_route53_zone.private.zone_id
# }

# output "private_zone_name" {
#   description = "Private hosted zone name."
#   value       = aws_route53_zone.private.name
# }
