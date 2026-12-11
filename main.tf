resource "aws_vpc" "lab" {
  cidr_block           = "10.40.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "lab09-vpc" }
}
resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id
  tags   = { Name = "lab09-igw" }
}
data "aws_availability_zones" "available" {
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }
  tags = { Name = "lab09-public" }
}
resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.lab.id
  availability_zone = data.aws_availability_zones.available.names[count.index]
  cidr_block        = cidrsubnet(aws_vpc.lab.cidr_block, 8, count.index)
  tags              = { Name = "lab09-public-${count.index + 1}" }
}
resource "aws_route_table_association" "public" {
  count          = 2
  route_table_id = aws_route_table.public.id
  subnet_id      = aws_subnet.public[count.index].id
}
variable "client_cidr" {
  description = "Public IPv4 address of the client in /32 format"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.client_cidr)) && endswith(var.client_cidr, "/32")
    error_message = "Enter one public IPv4 address with /32."
  }
}
resource "aws_security_group" "postgres" {
  name_prefix = "postgres-"
  vpc_id      = aws_vpc.lab.id
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.client_cidr]
  }

}

resource "aws_db_subnet_group" "lab" {
  name_prefix = "lab09-"
  subnet_ids  = aws_subnet.public[*].id
}
resource "aws_db_instance" "lab" {
  identifier_prefix           = "lab09-postgres-"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = "delivery"
  username                    = "labadmin"
  manage_master_user_password = true
  multi_az                    = false
  publicly_accessible         = true
  db_subnet_group_name        = aws_db_subnet_group.lab.name
  vpc_security_group_ids      = [aws_security_group.postgres.id]
  backup_retention_period     = 0
  skip_final_snapshot         = true
  depends_on                  = [aws_route_table_association.public]
}
output "host" {
  value = aws_db_instance.lab.address
}
output "database" {
  value = aws_db_instance.lab.db_name
}
output "username" {
  value = aws_db_instance.lab.username
}
output "secret_arn" {
  value = aws_db_instance.lab.master_user_secret[0].secret_arn
}
