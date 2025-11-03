# Get EKS Cluster Details
data "aws_eks_cluster" "cluster" {
  name = module.eks.cluster_name
  depends_on = [ module.eks ]
}

# Get Authentication Token for EKS Cluster
data "aws_eks_cluster_auth" "cluster" {
  name = module.eks.cluster_name
  depends_on = [ module.eks ]
}


provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.cluster.token
}

resource "kubernetes_namespace" "demo" {
  metadata {
    name = "demo"
  }
  depends_on = [ module.eks ]
}

resource "kubernetes_secret" "mongo_auth" {
  metadata {
    name      = "mongo-auth"
    namespace = kubernetes_namespace.demo.metadata[0].name
  }
  data = {
    mongodb-root-password = base64encode(var.mongo_root_password)
    mongodb-passwords      = base64encode(var.mongo_user_password)
  }
  type = "Opaque"
}
