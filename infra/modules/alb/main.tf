resource "aws_lb" "alb-cyberchef" {
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.albsg.id]
  subnets = [
    var.pubsubnet-az1,
    var.pubsubnet-az2
  ]

  tags = {
    Name        = "${var.project_name}-alb"
    Environment = var.environment
  }
}


resource "aws_lb_listener" "http-traffic" {
  load_balancer_arn = aws_lb.alb-cyberchef.arn
  port              = var.http-port
  protocol          = "HTTP"


  default_action {
    type = "redirect"
    redirect {
      port        = var.https-port
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https-traffic" {
  load_balancer_arn = aws_lb.alb-cyberchef.arn
  port              = var.https-port
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cyberchef-tg.arn
  }
}



resource "aws_lb_target_group" "cyberchef-tg" {
  name        = "${var.project_name}-${var.environment}-tg"
  port        = var.tg-port
  protocol    = "HTTP"
  target_type = var.target_type
  vpc_id      = var.vpc-id

  health_check {
    path = "/health"
  }
}

resource "aws_security_group" "albsg" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = " restrict traffic within alb "
  vpc_id      = var.vpc-id

  tags = {
    Name        = "${var.project_name}-alb-sg"
    Environment = var.environment
  }
}


resource "aws_vpc_security_group_ingress_rule" "inbound-alb" {
  for_each          = toset(["80", "443"])
  security_group_id = aws_security_group.albsg.id
  cidr_ipv4         = var.cidr-inbound
  from_port         = each.value
  ip_protocol       = "tcp"
  to_port           = each.value
}


resource "aws_vpc_security_group_egress_rule" "outbound-alb" {
  security_group_id = aws_security_group.albsg.id
  cidr_ipv4         = var.cidr-outbound
  ip_protocol       = "-1"
}