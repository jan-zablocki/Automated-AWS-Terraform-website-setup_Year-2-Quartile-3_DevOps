##########################
##### IMPORTANT NOTE #####
##########################

#Currently prod config containing location of the backend redirects to localhost:8080/api/songs. For now, it has to be changed manually to the appropriate EC2 instance ip

# AWS setup
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# AWS Region
provider "aws" {
  region = "us-east-1"
}

##### General VPC setup #####
# VPC
resource "aws_vpc" "best-songs-ever-vpc" {
  cidr_block = "10.0.0.0/16"
  
  tags = {
    Name = "Best Songs Ever - Vpc"
  }
}

# Subnet
resource "aws_subnet" "best-song-ever-subnet" {
  vpc_id     = aws_vpc.best-songs-ever-vpc.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "Best Song Ever - Subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "best-song-ever-internet-gateway" {
  vpc_id = aws_vpc.best-songs-ever-vpc.id
  
  tags = {
    Name = "Best Song Ever - Internet Gateway"
  }
}

# Route Table
resource "aws_route_table" "best-song-ever-route-table" {
  vpc_id = aws_vpc.best-songs-ever-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.best-song-ever-internet-gateway.id
  }

  tags = {
    Name = "Best Song Ever - Route Table"
  }
}

# Route Table Association
resource "aws_route_table_association" "best-song-ever-route-table-association" {
  subnet_id      = aws_subnet.best-song-ever-subnet.id
  route_table_id = aws_route_table.best-song-ever-route-table.id
}

##### Database setup #####
# Create security group for database
resource "aws_security_group" "best-song-ever-database-security-group" {
  name        = "Best Song Ever - Database Security Group"
  description = "Allow inbound database traffic from current VPC only, ssh from anywhere and outbound anywhere"
  vpc_id      = "${aws_vpc.best-songs-ever-vpc.id}" 

  # SSH ingress from anywhere
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  # Database ingress from local subnet
  ingress {
    from_port   = 3306  #Port for mariaDB
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.best-song-ever-subnet.cidr_block]  
  }

  # Any egress to anywhere
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"] 
  }
}

# Create database EC2 instance
resource "aws_instance" "best-song-ever-database-instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t2.micro"
  vpc_security_group_ids      = [aws_security_group.best-song-ever-database-security-group.id]
  subnet_id                   = aws_subnet.best-song-ever-subnet.id 
  associate_public_ip_address = true
  user_data_replace_on_change = true

  tags = {
    Name = "Best Song Ever - Database"
  }
} 

##### Backend setup #####
# Create security group for backend
resource "aws_security_group" "best-song-ever-backend-security-group" {
  name        = "Best Song Ever - Backend Security Group"
  description = "Allow 8080 & SSH traffic from anywhere and outbound anywhere"
  vpc_id      = "${aws_vpc.best-songs-ever-vpc.id}" 

  # SSH ingress from anywhere
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  # HTTP ingress from anywhere
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  # Any egress to anywhere
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"] 
  }
}

# Create backend EC2 instance
resource "aws_instance" "best-song-ever-backend-instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t2.micro"
  vpc_security_group_ids      = [aws_security_group.best-song-ever-backend-security-group.id]
  subnet_id                   = aws_subnet.best-song-ever-subnet.id 
  associate_public_ip_address = true
  user_data_replace_on_change = true

  tags = {
    Name = "Best Song Ever - Backend"
  }
} 

##### Frontend setup #####
# Create a S3 bucket
resource "aws_s3_bucket" "best-song-ever-frontend-bucket" {
  bucket = "best-song-ever-frontend-bucket"
  force_destroy = true
}

# Access rules for the bucket - Allowing to access the static website by anyone from anywhere in a secure way (both resources)
resource "aws_s3_bucket_public_access_block" "best-song-ever-frontend-static-website-public-access-block" {
  bucket = aws_s3_bucket.best-song-ever-frontend-bucket.id
  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "best-song-ever-static-website-bucket-policy" {
  bucket = aws_s3_bucket.best-song-ever-frontend-bucket.id
  policy = <<POLICY
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::best-song-ever-frontend-bucket/*"
        }
    ]
}
POLICY
  depends_on = [aws_s3_bucket_public_access_block.best-song-ever-frontend-static-website-public-access-block]
}

# Setup a static website which will start with index.html
resource "aws_s3_bucket_website_configuration" "best-song-ever-frontend-static-website-configuration" {
  bucket = aws_s3_bucket.best-song-ever-frontend-bucket.id
  index_document {
    suffix = "index.html"
  }
  depends_on = [aws_s3_bucket_policy.best-song-ever-static-website-bucket-policy]
}

resource "aws_s3_object" "best-song-ever-frontend-files" {
  bucket = aws_s3_bucket.best-song-ever-frontend-bucket.id
  key = "index.html"
}

output "S3-bucket-link" {
  value = aws_s3_bucket.best-song-ever-frontend-bucket.bucket_domain_name
}