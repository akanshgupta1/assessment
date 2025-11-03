resource "aws_ecr_repository" "demo_app" {
  name                 = "${var.project_name}-ecr"
  image_tag_mutability = "MUTABLE"
  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = var.tags
}

data "aws_iam_policy" "ecr_read" {
  arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "node_ecr_read" {
  role       = module.eks.eks_managed_node_groups["ng1"].iam_role_name
  policy_arn = data.aws_iam_policy.ecr_read.arn
  depends_on = [module.eks]
}
