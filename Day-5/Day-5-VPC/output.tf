output "vpc_id" {
  value = aws_vpc.sg_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.sg_public.id
}

output "private_subnet_id" {
  value = aws_subnet.sg_private.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.sg_igw.id
}