output "available_azs" {
  value = data.aws_availability_zones.available_azs
}

output "default_rtb" {
  value = data.aws_route_table.default
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "igw_id" {
  value = aws_internet_gateway.main.id 
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  value = aws_subnet.database[*].id
}

output "eip_id" {
  value = aws_eip.main.id 
}

output "ngw_id" {
  value = aws_nat_gateway.main.id 
}

output "public_rtb_id" {
  value = aws_route_table.public.id 
}

output "private_rtb_id" {
  value = aws_route_table.private.id 
}

output "database_rtb_id" {
  value = aws_route_table.database.id 
}

output "peering_connection_id" {
  value = aws_vpc_peering_connection.main[0].id
}
