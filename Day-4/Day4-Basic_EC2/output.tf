# contains the output definitions for the infrastructure

output "Public_IP"{
    value = aws_instance.my_ec2_instance.*.public_ip
}

output "Private_IP"{
    value = aws_instance.my_ec2_instance.*.private_ip
}