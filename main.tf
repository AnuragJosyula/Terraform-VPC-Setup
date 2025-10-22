resource "aws_vpc" "myvpc" {
    cidr_block = var.cidr_block
}


resource "aws_subnet" "subnet1" {
    vpc_id = aws_vpc.myvpc.id 
    cidr_block = "10.0.1.0/24"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true
}


resource "aws_subnet" "subnet2" {
    vpc_id = aws_vpc.myvpc.id 
    cidr_block = "10.0.0.0/24"
    availability_zone = "us-east-1b"
    map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.myvpc.id
}

resource "aws_route_table" "myrt" {
    vpc_id = aws_vpc.myvpc.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
}
resource "aws_route_table_association" "myrt_assoc1" {
    subnet_id = aws_subnet.subnet1.id
    route_table_id = aws_route_table.myrt.id
  
}

resource "aws_route_table_association" "myrt_assoc2" {
    subnet_id = aws_subnet.subnet2.id
    route_table_id = aws_route_table.myrt.id
}

resource "aws_security_group" "web-sg" {
  name        = "web-sg"
  vpc_id      = aws_vpc.myvpc.id

ingress {
    description = "HTTP from VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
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
    Name = "Web-sg"
  }
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "anurag-josyula-200117"
}

resource "aws_instance" "webserver1" {
  ami                    = "ami-03c4f11b50838ab5d"
  instance_type          = "t2.micro"
  vpc_security_group_ids = [aws_security_group.web-sg.id]
  subnet_id              = aws_subnet.subnet1.id
  user_data              = file("userdata.sh")   # ← FIXED
}

resource "aws_instance" "webserver2" {
  ami                    = "ami-03c4f11b50838ab5d"
  instance_type          = "t2.micro"
  vpc_security_group_ids = [aws_security_group.web-sg.id]
  subnet_id              = aws_subnet.subnet2.id
  user_data              = file("userdata1.sh")  # ← FIXED
}

resource "aws_alb" "myalb" {
    name               = "my-alb"
    internal           = false
    load_balancer_type = "application"
    security_groups    = [aws_security_group.web-sg.id]
    subnets            = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]
}

resource "aws_lb_target_group" "mylb_tg" {
    name     = "my-tg"
    port     = 80
    protocol = "HTTP"
    vpc_id   = aws_vpc.myvpc.id
    health_check {
        path                = "/"
        port = "80"
        protocol            = "HTTP"
    }
}

resource "aws_lb_target_group_attachment" "attachments" {
    target_group_arn = aws_lb_target_group.mylb_tg.arn
    target_id        = aws_instance.webserver1.id
    port             = 80
}
resource "aws_lb_target_group_attachment" "attachments2" {
    target_group_arn = aws_lb_target_group.mylb_tg.arn
    target_id        = aws_instance.webserver2.id
    port             = 80
}

resource "aws_lb_listener" "myalb_listener" {
    load_balancer_arn = aws_alb.myalb.arn
    port              = "80"
    protocol          = "HTTP"

    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.mylb_tg.arn
    }
}

output "loadbalancerdns" {
    value = aws_alb.myalb
}



