# Configuration data for Ubuntu 22.04 LTS for x86_64 platform
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

variable "user_name" {
  description = "The user creating this infrastructure"
  default     = "application"
}

variable "user_department" {
  description = "The organization the user belongs to: dev, prod, qa"
  default     = "prod"
}
