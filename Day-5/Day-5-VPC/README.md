# Day-5 VPC

## Requirement

Provision an AWS VPC with one public subnet and one private subnet, with internet access enabled for the public subnet only.

## Implementation

### Provider (`provider.tf`)
- Configures the `aws` provider using the region from `var.aws_region`.

### Variables (`variables.tf`)
| Variable | Description | Default |
|---|---|---|
| `aws_region` | AWS region to deploy into | `us-east-1` |
| `vpc_cidr` | CIDR block for the VPC | `10.0.0.0/16` |
| `public_subnet_cidr` | CIDR block for the public subnet | `10.0.1.0/24` |
| `private_subnet_cidr` | CIDR block for the private subnet | `10.0.2.0/24` |

### Resources (`main.tf`)
- **Data source** `aws_availability_zones.available` — looks up available AZs in the region; the first AZ (`names[0]`) is used for both subnets.
- **VPC** `aws_vpc.sg_vpc` — created with `vpc_cidr`, DNS support and DNS hostnames enabled.
- **Internet Gateway** `aws_internet_gateway.sg_igw` — attached to the VPC.
- **Public Subnet** `aws_subnet.sg_public` — CIDR `public_subnet_cidr`, in the first available AZ, with `map_public_ip_on_launch = true` so launched instances get a public IP.
- **Private Subnet** `aws_subnet.sg_private` — CIDR `private_subnet_cidr`, in the first available AZ, no public IP mapping.
- **Route Tables**:
  - `aws_route_table.sg_public_rt` — route table for the public subnet.
  - `aws_route_table.sg_private_rt` — route table for the private subnet (no routes defined, so no outbound internet access).
- **Route** `aws_route.public_internet_route` — adds a `0.0.0.0/0` route to the public route table, pointing to the Internet Gateway.
- **Route Table Associations**:
  - `aws_route_table_association.public_assoc` — associates the public subnet with the public route table.
  - `aws_route_table_association.private_assoc` — associates the private subnet with the private route table.

### Outputs (`output.tf`)
| Output | Value |
|---|---|
| `vpc_id` | ID of `aws_vpc.sg_vpc` |
| `public_subnet_id` | ID of `aws_subnet.sg_public` |
| `private_subnet_id` | ID of `aws_subnet.sg_private` |
| `internet_gateway_id` | ID of `aws_internet_gateway.sg_igw` |
