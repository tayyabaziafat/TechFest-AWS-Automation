# STEP 1: Create VPC

resource "aws_vpc" "techfest_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "TechFest-VPC"
    Environment = "Lab"
  }
}


# STEP 2: Create Internet Gateway

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.techfest_vpc.id

  tags = {
    Name = "TechFest-IGW"
  }
}


# STEP 3: Create first public subnet

resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "TechFest-Public-Subnet-1"
  }
}


# STEP 4: Create second public subnet

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "TechFest-Public-Subnet-2"
  }
}


# STEP 5: Create route table

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.techfest_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "TechFest-Public-RouteTable"
  }
}


# STEP 6: Associate first subnet

resource "aws_route_table_association" "subnet_1_association" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}


# STEP 7: Associate second subnet

resource "aws_route_table_association" "subnet_2_association" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}
# STEP 8: Security Group for Load Balancer

resource "aws_security_group" "alb_sg" {
  name        = "TechFest-ALB-SG"
  description = "Allow HTTP traffic to load balancer"
  vpc_id      = aws_vpc.techfest_vpc.id

  ingress {
    description = "Allow HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "TechFest-ALB-SG"
  }
}


# STEP 9: Security Group for EC2

resource "aws_security_group" "ec2_sg" {
  name        = "TechFest-EC2-SG"
  description = "Allow SSH and HTTP from load balancer"
  vpc_id      = aws_vpc.techfest_vpc.id

  # SSH access only from your IP

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # HTTP access from load balancer only

  ingress {
    description     = "HTTP from Load Balancer"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "TechFest-EC2-SG"
  }
}
# STEP 10: Import public key into AWS

resource "aws_key_pair" "techfest_key" {
  key_name   = "TechFest-Key"
  public_key = file("~/.ssh/techfest_key.pub")
}


# STEP 11: Find latest Ubuntu 22.04 AMI

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}


# STEP 12: Create two EC2 instances

resource "aws_instance" "web_server" {
  count = var.server_count

  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  subnet_id = count.index == 0 ? aws_subnet.public_1.id : aws_subnet.public_2.id

  vpc_security_group_ids = [
    aws_security_group.ec2_sg.id
  ]

  key_name = aws_key_pair.techfest_key.key_name

  associate_public_ip_address = true

  tags = {
    Name        = "TechFest-Server-${count.index + 1}"
    Environment = "Lab"
    Project     = "TechFest"
  }
}
# STEP 13: Create Application Load Balancer

resource "aws_lb" "techfest_alb" {
  name               = "techfest-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]

  subnets = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]

  tags = {
    Name = "TechFest-LoadBalancer"
  }
}


# STEP 14: Create Target Group

resource "aws_lb_target_group" "techfest_tg" {
  name     = "techfest-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.techfest_vpc.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "TechFest-Target-Group"
  }
}


# STEP 15: Attach EC2 instances to Target Group

resource "aws_lb_target_group_attachment" "server_attachment" {
  count = var.server_count

  target_group_arn = aws_lb_target_group.techfest_tg.arn
  target_id        = aws_instance.web_server[count.index].id
  port             = 80
}


# STEP 16: Create HTTP Listener

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.techfest_alb.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.techfest_tg.arn
  }
}
