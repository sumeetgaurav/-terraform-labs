output "public_ip_mumbai" {
  value = aws_instance.mumbai.public_ip
}

output "public_ip_vir" {
  value = aws_instance.virginia.public_ip
}