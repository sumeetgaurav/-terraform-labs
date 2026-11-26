data "aws_availability_zones" "available" { 
  state = "available"
}

# ---------------- VPC ----------------
resource "aws_vpc" "sg_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "sg-vpc"
  }
}

# ---------------- Internet Gateway ----------------
resource "aws_internet_gateway" "sg_igw" {
  vpc_id = aws_vpc.sg_vpc.id
  tags = {
    Name = "sg-igw"
  }
}

# ---------------- Subnets ----------------
resource "aws_subnet" "sg_public" {
  vpc_id                  = aws_vpc.sg_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "sg-public"
  }
}

resource "aws_subnet" "sg_private" {
  vpc_id            = aws_vpc.sg_vpc.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "sg-private"
  }
}

# ---------------- Route Tables ----------------
resource "aws_route_table" "sg_public_rt" {
  vpc_id = aws_vpc.sg_vpc.id

  tags = {
    Name = "sg-public-rt"
  }
}

resource "aws_route_table" "sg_private_rt" {
  vpc_id = aws_vpc.sg_vpc.id

  tags = {
    Name = "sg-private-rt"
  }
}

# ---------------- Routes ----------------
# Public subnet reaches the internet via IGW through the public RT
resource "aws_route" "public_internet_route" {
  route_table_id         = aws_route_table.sg_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.sg_igw.id
}

# ---------------- Route Table Associations ----------------
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.sg_public.id
  route_table_id = aws_route_table.sg_public_rt.id
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.sg_private.id
  route_table_id = aws_route_table.sg_private_rt.id
}