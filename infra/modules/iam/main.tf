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


# OIDC provider has been configured already with previous projects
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
  description = "policy to only allow necessary permissions to push and pull images from the it tools repo"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ECRRepositoryPushPull",
      "Effect": "Allow",
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
        "ecr:PutImage"
      ],
      "Resource": "${var.repo-cyberchef}"
    },
    {
      "Sid": "ECRAuthentication",
      "Effect": "Allow",
      "Action": "ecr:GetAuthorizationToken",
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "github-ecr" {
  role       = aws_iam_role.OIDC-connect.name
  policy_arn = aws_iam_policy.github-ecr-policy.arn
}