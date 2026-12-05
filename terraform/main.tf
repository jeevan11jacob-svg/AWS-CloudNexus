
resource "aws_vpc" "cloudnexus_vpc" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "CloudNexus-VPC"
  }
}
resource "aws_subnet" "cloudnexus_public_subnet" {
  vpc_id                  = aws_vpc.cloudnexus_vpc.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "CloudNexus-Public-Subnet"
    Type = "Public"
  }
}
resource "aws_internet_gateway" "cloudnexus_igw" {
  vpc_id = aws_vpc.cloudnexus_vpc.id

  tags = {
    Name = "CloudNexus-Internet-Gateway"
  }
}
resource "aws_route_table" "cloudnexus_public_rt" {
  vpc_id = aws_vpc.cloudnexus_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.cloudnexus_igw.id
  }

  tags = {
    Name = "CloudNexus-Public-Route-Table"
  }
}

resource "aws_route_table_association" "cloudnexus_public_rta" {
  subnet_id      = aws_subnet.cloudnexus_public_subnet.id
  route_table_id = aws_route_table.cloudnexus_public_rt.id
}
resource "aws_security_group" "cloudnexus_sg" {
  name        = "CloudNexus-Security-Group"
  description = "Security group for AWS CloudNexus"
  vpc_id      = aws_vpc.cloudnexus_vpc.id

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["157.51.231.8/32"]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "CloudNexus-Security-Group"
  }
}