resource "aws_ecs_cluster" "cyberchef" {
  name = "${var.project_name}-${var.environment}-cluster"

  tags = {
    Name        = "${var.project_name}-cluster"
    Environment = var.environment
  }
}

resource "aws_ecs_task_definition" "cyberchef-app" {
  family                   = "${var.project_name}-${var.environment}-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = var.cpu_allocation
  memory = var.memory_allocation

  execution_role_arn = var.task-execute-role
  task_role_arn      = var.task-role

  container_definitions = <<TASK_DEFINITION
[
  {
    "name": "${var.project_name}-container",
    "image": "${var.image-url}",
    "essential": true,

    "portMappings": [
      {
        "containerPort": ${var.container-port}
      }
    ],

     "logConfiguration": {
                "logDriver": "awslogs",
                "options": {
                    "awslogs-create-group": "true",
                    "awslogs-group": "${aws_cloudwatch_log_group.ecs-status.name}",
                    "awslogs-region": "eu-west-2",
                    "awslogs-stream-prefix": "ecs"
     
  }           }
  }
]
TASK_DEFINITION

  # Used ARM64 to match the container image architecture
  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  tags = {
    Name        = "${var.project_name}-task"
    Environment = var.environment
  }

}

# Sends container info to CloudWatch for debugging
resource "aws_cloudwatch_log_group" "ecs-status" {
  name              = "${var.project_name}-cloudwatch-log"
  retention_in_days = var.retention_in_days

  tags = {
    Name        = "${var.project_name}-cloudwatch-log"
    Environment = var.environment
  }
}


resource "aws_ecs_service" "cyberchef-service" {
  name            = "${var.project_name}-${var.environment}-service"
  cluster         = aws_ecs_cluster.cyberchef.id
  launch_type     = "FARGATE"
  task_definition = aws_ecs_task_definition.cyberchef-app.arn
  desired_count   = var.desired_count


  network_configuration {
    subnets          = [var.privsubnet-az1, var.privsubnet-az2]
    security_groups  = [aws_security_group.sg-ecs.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.tg-arn
    container_name   = "${var.project_name}-container"
    container_port   = var.container-port
  }


  alarms {
    enable   = true
    rollback = true
    alarm_names = [
      aws_cloudwatch_metric_alarm.cyberchef.alarm_name
    ]
  }

  lifecycle {
    ignore_changes = [task_definition]
  }

  tags = {
    Name        = "${var.project_name}-service"
    Environment = var.environment
  }

}

# Monitors ECS CPU utilisation and triggers alarm if average usgae is 80% or higher 
resource "aws_cloudwatch_metric_alarm" "cyberchef" {
  alarm_name          = "${var.project_name}-${var.environment}-alarm"
  comparison_operator = var.comparison_operator
  evaluation_periods  = var.evaluation_periods
  metric_name         = var.metric_name
  namespace           = var.namespace
  period              = var.period
  statistic           = var.statistic
  threshold           = var.threshold

  dimensions = {
    ClusterName = aws_ecs_cluster.cyberchef.name
    ServiceName = "${var.project_name}-${var.environment}-service"
  }

  alarm_description = "monitors ecs cpu utilization"

  tags = {
    Name        = "${var.project_name}-alarm"
    Environment = var.environment
  }
}

resource "aws_security_group" "sg-ecs" {
  name        = "${var.project_name}-sg"
  description = "Allow inbound traffic and outbound traffic for ecs application"
  vpc_id      = var.vpc-id

  tags = {
    Name        = "${var.project_name}-sg"
    Environment = var.environment
  }
}

resource "aws_vpc_security_group_ingress_rule" "inbound-ecs" {
  security_group_id            = aws_security_group.sg-ecs.id
  from_port                    = var.container-port
  ip_protocol                  = "tcp"
  to_port                      = var.container-port
  referenced_security_group_id = var.alb-sg
}


resource "aws_vpc_security_group_egress_rule" "outbound-ecs" {
  security_group_id = aws_security_group.sg-ecs.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}