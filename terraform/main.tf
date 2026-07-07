
############################
# Resource
## Default VPC
############################

data "aws_vpc" "default" {
  default = true
}

############################
# Default Subnet
############################

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

####################################
# Security Group
####################################

resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-web-sg"
  description = "Security Group for Web Server"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"

    from_port = 80
    to_port   = 80
    protocol  = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"

    from_port = 22
    to_port   = 22
    protocol  = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
  description = "Flask Application"

  from_port   = 5000
  to_port     = 5000
  protocol    = "tcp"

  cidr_blocks = ["0.0.0.0/0"]
}

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

####################################
# EC2 Instance (Web Server)
####################################

resource "aws_instance" "web" {
  ami           = "ami-0df7a207adb9748c7" # Ubuntu 24.04 (ap-southeast-1)
  instance_type = var.instance_type

  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  key_name = var.key_name

  user_data = file("${path.module}/user-data.sh")

  tags = {
    Name = "${var.project_name}-web-server"
  }
}

####################################
# Target Group
####################################

resource "aws_lb_target_group" "web_tg" {
  name     = "${var.project_name}-tg"
  port     = 5000
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}

####################################
# Target Group Attachment
####################################

resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web.id
  port             = 5000
}

####################################
# Application Load Balancer
####################################

resource "aws_lb" "web_alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.web_sg.id]
  subnets         = data.aws_subnets.default.ids

  tags = {
    Name = "${var.project_name}-alb"
  }
}

####################################
# Listener
####################################

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web_alb.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}