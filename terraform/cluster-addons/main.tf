resource "helm_release" "karpenter_crd" {
  name             = "karpenter-crd"
  namespace        = "kube-system"
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter-crd"
  version          = "1.9.0"
  create_namespace = false
  wait             = false
  timeout          = 120
}

resource "time_sleep" "wait_for_karpenter_crds" {
  depends_on = [helm_release.karpenter_crd]

  create_duration = "20s"
}

resource "helm_release" "karpenter" {
  name             = "karpenter"
  namespace        = "kube-system"
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter"
  version          = "1.9.0"
  create_namespace = false
  atomic           = true
  cleanup_on_fail  = true
  timeout          = 900

  values = [
    yamlencode({
      replicas = 1
      settings = {
        clusterName       = local.cluster_name
        clusterEndpoint   = data.aws_eks_cluster.this.endpoint
        interruptionQueue = local.karpenter_interruption_queue_name
      }
      serviceAccount = {
        name = "karpenter"
        annotations = {
          "eks.amazonaws.com/role-arn" = local.karpenter_controller_role_arn
        }
      }
    })
  ]

  depends_on = [time_sleep.wait_for_karpenter_crds]
}

resource "helm_release" "karpenter_resources" {
  name             = "karpenter-resources"
  namespace        = "kube-system"
  chart            = "${path.module}/charts/karpenter-resources"
  create_namespace = false
  atomic           = true
  cleanup_on_fail  = true
  timeout          = 600
  wait             = false

  values = [
    yamlencode({
      discoveryTag = local.discovery_tag
      nodeRole     = local.karpenter_node_role_name
      tags         = local.tags
    })
  ]

  depends_on = [
    helm_release.karpenter,
    time_sleep.wait_for_karpenter_crds
  ]
}
