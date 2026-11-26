output "instance_id"{
    value = aws_instance.my_ec2_instance.id
}

output "instance_public_ip"{
    value = aws_instance.my_ec2_instance.public_ip
}

output "instance_private_ip"{
    value = aws_instance.my_ec2_instance.private_ip
}

output "instance_arn"{
    value = aws_instance.my_ec2_instance.arn
}

output "security_groups"{
    value = aws_instance.my_ec2_instance.security_groups
}

output "key_name"{
    value = aws_instance.my_ec2_instance.key_name
}