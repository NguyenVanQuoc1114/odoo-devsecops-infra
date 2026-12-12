data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# IAM Role & Instance Profile cho EC2 CI/CD (Jenkins + SonarQube)
resource "aws_iam_role" "cicd" {
  name               = "${var.project_name}-cicd-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${var.project_name}-cicd-ec2-role"
    Role = "cicd"
  }
}

data "aws_iam_policy_document" "cicd_ecr" {
  statement {
    sid       = "ECRAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "ECRPushPull"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:DescribeRepositories",
      "ecr:ListImages",
    ]
    resources = [var.ecr_repository_arn]
  }
}

resource "aws_iam_role_policy" "cicd_ecr" {
  name   = "${var.project_name}-cicd-ecr-policy"
  role   = aws_iam_role.cicd.id
  policy = data.aws_iam_policy_document.cicd_ecr.json
}

resource "aws_iam_role_policy_attachment" "cicd_ssm" {
  role       = aws_iam_role.cicd.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "cicd" {
  name = "${var.project_name}-cicd-ec2-profile"
  role = aws_iam_role.cicd.name
}

# IAM Role & Instance Profile cho các node RKE2 (pull ECR image)
resource "aws_iam_role" "rke2_node" {
  name               = "${var.project_name}-rke2-node-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${var.project_name}-rke2-node-role"
    Role = "rke2-node"
  }
}

resource "aws_iam_role_policy_attachment" "rke2_ecr_readonly" {
  role       = aws_iam_role.rke2_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "rke2_ssm" {
  role       = aws_iam_role.rke2_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "rke2_node" {
  name = "${var.project_name}-rke2-node-profile"
  role = aws_iam_role.rke2_node.name
}
