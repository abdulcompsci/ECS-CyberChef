data "aws_iam_policy_document" "task-assume" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}


# task role intentionally has no permissions since it doesnt call AWS APIs

resource "aws_iam_role" "task-role" {
  name               = var.taskrole-name
  assume_role_policy = data.aws_iam_policy_document.task-assume.json

  tags = {
    Name        = "${var.project_name}-ecs-task-role"
    Environment = var.environment
  }
}



resource "aws_iam_role" "execute-role" {
  name               = var.taskexecute-name
  assume_role_policy = data.aws_iam_policy_document.task-assume.json

  tags = {
    Name        = "${var.project_name}-ecs-execute-role"
    Environment = var.environment
  }
}


resource "aws_iam_role_policy_attachment" "execute-policy" {
  role       = aws_iam_role.execute-role.name
  policy_arn = var.execution_policy
}


data "aws_iam_openid_connect_provider" "github" {
  url = var.url-github
}


resource "aws_iam_role" "OIDC-connect" {
  name = "${var.project_name}-OIDC"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "${data.aws_iam_openid_connect_provider.github.arn}"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "${var.oidc-subject}"
        }
      }
    }
  ]
}
EOF

  tags = {
    Name        = "${var.project_name}-OIDC"
    Environment = var.environment
  }
}



resource "aws_iam_policy" "github-ecr-policy" {
  name        = "${var.project_name}-github-ecr-policy"
  description = "Allows GitHub Actions to push and pull images from CyberChef ECR"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ECRRepositoryPushPull"
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage"
        ]

        Resource = var.repo-cyberchef
      },
      {
        Sid    = "ECRAuthentication"
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "github-ecr" {
  role       = aws_iam_role.OIDC-connect.name
  policy_arn = aws_iam_policy.github-ecr-policy.arn
}


# permissions to deploy new versions of application to ECS

resource "aws_iam_policy" "github-ecs-policy" {
  name        = "${var.project_name}-github-ecs-policy"
  description = "Allows GitHub Actions to deploy CyberChef to ECS"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "TaskDefinition"
        Effect = "Allow"

        Action = [
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition",
          "ecs:TagResource",
        ]

        Resource = "*"
      },
      {
        Sid    = "DeployService"
        Effect = "Allow"

        Action = [
          "ecs:UpdateService",
          "ecs:DescribeServices",
          "ecs:TagResource",
        ]

        Resource = var.ecs-service-arn
      },
      {
        Sid    = "PassECSRoles"
        Effect = "Allow"

        Action = [
          "iam:PassRole"
        ]

        Resource = [
          aws_iam_role.task-role.arn,
          aws_iam_role.execute-role.arn
        ]
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "github-ecs" {
  role       = aws_iam_role.OIDC-connect.name
  policy_arn = aws_iam_policy.github-ecs-policy.arn
}



resource "aws_iam_role" "terraform-deploy-role" {
  name               = "${var.project_name}-terraform-deploy"
  assume_role_policy = aws_iam_role.OIDC-connect.assume_role_policy
}


resource "aws_iam_policy" "terraform-s3" {
  name = "${var.project_name}-terraform-s3"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "s3:ListBucket"
        ]

        Resource = var.bucket-arn
      },
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]

        Resource = var.terraform-state
      },
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]

        Resource = "${var.terraform-state}.tflock"
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "github-s3" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = aws_iam_policy.terraform-s3.arn
}

# allows terraform to read IAM roles and policies for ECS tasks in deploy pipeline

resource "aws_iam_policy" "terraform-iam" {
  name = "${var.project_name}-terraform-iam"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "readIAM"
        Effect = "Allow"

        Action = [
          "iam:GetRole",
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListAttachedRolePolicies",
          "iam:ListRoleTags",
          "iam:ListRolePolicies",
          "iam:ListOpenIDConnectProviders",
          "iam:GetOpenIDConnectProvider"
        ]

        Resource = "*"
      },
      {
        Sid    = "ecsroles"
        Effect = "Allow"

        Action = [
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:PassRole",
          "iam:TagRole",
          "iam:UntagRole",
          "iam:UpdateAssumeRolePolicy"
        ]

        Resource = [
          aws_iam_role.task-role.arn,
          aws_iam_role.execute-role.arn
        ]
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "terraform-iam" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = aws_iam_policy.terraform-iam.arn
}


resource "aws_iam_role_policy_attachment" "terraform-ecs" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.ecs-policy-arn
}

resource "aws_iam_role_policy_attachment" "terraform-vpc" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.vpc-policy-arn
}

resource "aws_iam_role_policy_attachment" "terraform-alb" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.alb-policy-arn
}

resource "aws_iam_role_policy_attachment" "terraform-route53" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.route53-policy-arn
}

resource "aws_iam_role_policy_attachment" "terraform-acm" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.acm-policy-arn
}

resource "aws_iam_role_policy_attachment" "terraform-ecr" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.ecr-policy-arn
}

resource "aws_iam_role_policy_attachment" "cloudwatch-logs" {
  role       = aws_iam_role.terraform-deploy-role.name
  policy_arn = var.cloudwatch-policy-arn
}