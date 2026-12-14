module "cluster" {
  source = "./modules/cluster"
  nom    = var.nom_cluster
}

module "argocd" {
  source        = "./modules/argocd"
  version_chart = var.version_argocd
  depot         = var.depot
  depends_on    = [module.cluster]
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster.endpoint
    client_certificate     = module.cluster.client_certificate
    client_key             = module.cluster.client_key
    cluster_ca_certificate = module.cluster.cluster_ca_certificate
  }
}

# Les ressources ont changé d'adresse en passant dans les modules :
# ces blocs évitent que Terraform les détruise puis les recrée.
moved {
  from = kind_cluster.this
  to   = module.cluster.kind_cluster.this
}

moved {
  from = helm_release.argocd
  to   = module.argocd.helm_release.argocd
}
