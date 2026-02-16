################################################################################
# Istio Namespace
################################################################################

resource "kubernetes_namespace_v1" "istio_system" {
  metadata {
    name = "istio-system"
  }
}

################################################################################
# Istio Base Chart
################################################################################

resource "helm_release" "istio_base" {
  name       = "istio-base"
  repository = local.istio_chart_url
  chart      = "base"
  version    = local.istio_chart_version
  namespace  = kubernetes_namespace_v1.istio_system.metadata[0].name

  depends_on = [module.eks]
}

################################################################################
# Istio Control Plane (istiod)
################################################################################

resource "helm_release" "istiod" {
  name       = "istiod"
  repository = local.istio_chart_url
  chart      = "istiod"
  version    = local.istio_chart_version
  namespace  = kubernetes_namespace_v1.istio_system.metadata[0].name

  set {
    name  = "meshConfig.accessLogFile"
    value = "/dev/stdout"
  }

  depends_on = [helm_release.istio_base]
}

################################################################################
# Istio Ingress Gateway
################################################################################

resource "helm_release" "istio_ingressgateway" {
  name       = "istio-ingress"
  repository = local.istio_chart_url
  chart      = "gateway"
  version    = local.istio_chart_version
  namespace  = "istio-ingress"

  values = [
    yamlencode({
      labels = {
        istio = "ingressgateway"
      }
      service = {
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-type"            = "external"
          "service.beta.kubernetes.io/aws-load-balancer-nlb-target-type" = "ip"
          "service.beta.kubernetes.io/aws-load-balancer-scheme"          = "internet-facing"
          "service.beta.kubernetes.io/aws-load-balancer-attributes"      = "load_balancing.cross_zone.enabled=true"
        }
      }
    })
  ]

  depends_on = [helm_release.istiod]
}