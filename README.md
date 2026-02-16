# Istio Fundamentals on AWS EKS

<div align="center">

![Project art](./images/title.jpeg)

</div>

## Overview

This Terraform project deploys a fully functional **Istio service mesh** on an **Amazon EKS cluster**. It provides infrastructure-as-code for setting up a production-ready Kubernetes environment with Istio service mesh capabilities for traffic management, security policies, and observability.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│         AWS Account (us-west-2)                     │
├─────────────────────────────────────────────────────┤
│  ┌────────────────────────────────────────────┐    │
│  │  VPC (10.0.0.0/16)                         │    │
│  │  ├─ Public Subnets (3x AZs)                │    │
│  │  ├─ Private Subnets (3x AZs)               │    │
│  │  └─ NAT Gateway                            │    │
│  │                                             │    │
│  │  ┌───────────────────────────────────┐    │    │
│  │  │  EKS Cluster (v1.30)              │    │    │
│  │  │  ├─ Control Plane                 │    │    │
│  │  │  ├─ Managed Node Group (m5.large) │    │    │
│  │  │  │  └─ 2 nodes (min:1, max:5)    │    │    │
│  │  │  │                                │    │    │
│  │  │  ├─ Istio System Namespace        │    │    │
│  │  │  │  ├─ istio-base                │    │    │
│  │  │  │  └─ istiod (Control Plane)    │    │    │
│  │  │  │                                │    │    │
│  │  │  └─ Istio Ingress Namespace       │    │    │
│  │  │     └─ Istio Gateway (NLB)        │    │    │
│  │  │                                    │    │    │
│  │  └───────────────────────────────────┘    │    │
│  └────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────┘
```

## Features

- ✅ **Production-ready EKS Cluster** with managed node groups
- ✅ **Istio v1.20.2** service mesh installation
- ✅ **AWS Load Balancer Controller** for automatic NLB provisioning
- ✅ **Service-to-service communication** with Istio mTLS
- ✅ **Access logging** enabled for traffic analysis
- ✅ **Security group rules** for Istio webhook communication
- ✅ **Multi-AZ deployment** across 3 availability zones
- ✅ **VPC with NAT Gateway** for secure outbound traffic
- ✅ **Fully modular Terraform** configuration for easy customization

## Project Structure

```
istio-fundamentals/
├── terraform/
│   ├── main.tf              # Entry point (documentation only)
│   ├── provider.tf          # AWS, Kubernetes, Helm providers
│   ├── locals.tf            # Local variables and data sources
│   ├── cluster.tf           # EKS cluster configuration
│   ├── vpc.tf               # VPC, subnets, NAT gateway
│   ├── istio.tf             # Istio installation via Helm
│   ├── variables.tf         # Input variables
│   ├── outputs.tf           # Output values
│   ├── versions.tf          # Provider versions
│   └── terraform.tfstate    # Terraform state file
├── destroy-all.sh           # Script to destroy all resources
├── README.md                # This file
└── [other files]
```

## Prerequisites

Before deploying this infrastructure, ensure you have:

1. **AWS Account** - with appropriate IAM permissions
2. **Terraform** >= 1.0
3. **AWS CLI** - configured with credentials
4. **kubectl** - Kubernetes command-line tool
5. **Helm** - Kubernetes package manager

### Installation

```bash
# macOS
brew install terraform aws-cli kubectl helm

# Verify installations
terraform version
aws --version
kubectl version --client
helm version
```

## Quick Start

### 1. Initialize Terraform

```bash
cd terraform/
terraform init
```

### 2. Review Configuration

```bash
terraform plan
```

### 3. Deploy Infrastructure

```bash
terraform apply
```

This will:

- Create VPC with 3 public and 3 private subnets
- Deploy EKS cluster with 2 managed nodes
- Install Istio components (base, istiod, ingress gateway)
- Configure AWS Load Balancer Controller
- Create Istio system and ingress namespaces

### 4. Verify Installation

```bash
# Get cluster endpoint
aws eks describe-cluster --name istio-fundamentals --query 'cluster.endpoint'

# Verify Istio installation
kubectl get namespaces | grep istio
kubectl get pods -n istio-system
kubectl get pods -n istio-ingress

# Check Istio Ingress Gateway status
kubectl get service -n istio-ingress
```

## Configuration Variables

Key variables in `locals.tf`:

| Variable              | Value                | Description        |
| --------------------- | -------------------- | ------------------ |
| `name`                | `istio-fundamentals` | Cluster name       |
| `region`              | `us-west-2`          | AWS region         |
| `vpc_cidr`            | `10.0.0.0/16`        | VPC CIDR block     |
| `cluster_version`     | `1.30`               | Kubernetes version |
| `istio_chart_version` | `1.20.2`             | Istio version      |
| `instance_types`      | `m5.large`           | Node instance type |
| `desired_size`        | `2`                  | Desired node count |

### Customization

To customize the deployment, edit `terraform/locals.tf`:

```hcl
locals {
  name   = "my-cluster"           # Change cluster name
  region = "us-east-1"            # Change region
  vpc_cidr = "10.1.0.0/16"        # Change VPC CIDR

  istio_chart_version = "1.21.0"  # Update Istio version

  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

## File Descriptions

### Provider Configuration

- **provider.tf** - AWS, Kubernetes, and Helm provider setup with authentication

### Infrastructure

- **cluster.tf** - EKS cluster, managed node groups, security group rules for Istio webhooks
- **vpc.tf** - VPC, public/private subnets, NAT gateway, Kubernetes tags
- **locals.tf** - Centralized configuration, local variables, data sources

### Service Mesh

- **istio.tf** - Istio Helm releases: base, istiod, and ingress gateway with AWS NLB annotations

### Terraform

- **main.tf** - Entry point with file organization documentation
- **variables.tf** - Input variables (can be enhanced as needed)
- **outputs.tf** - Output values (cluster endpoint, etc.)
- **versions.tf** - Provider version constraints

## Outputs

After successful deployment, Terraform provides:

```bash
# View outputs
terraform output

# Access cluster
aws eks update-kubeconfig --name istio-fundamentals --region us-west-2
```

## Security Considerations

1. **Webhook Communication** - Security group rules allow ports 15017 and 15012 for Istio sidecar injection
2. **mTLS** - Istio enables mutual TLS between services
3. **Access Logging** - All mesh traffic is logged to stdout for analysis
4. **Private Subnets** - Worker nodes run in private subnets with NAT gateway
5. **Cluster Creator Admin** - Terraform identity has admin access for resource deployment

## Troubleshooting

### Webhook Failures

If you see webhook timeout errors, verify security group rules:

```bash
kubectl describe svc istiod -n istio-system
```

### Pod Stuck in Pending

Check node capacity:

```bash
kubectl top nodes
kubectl describe nodes
```

### Istio Ingress Gateway Not Getting LoadBalancer IP

Ensure AWS Load Balancer Controller is running:

```bash
kubectl get deployment -n kube-system | grep aws-load-balancer-controller
```

### Check Istio Logs

```bash
kubectl logs -n istio-system -l app=istiod -f
kubectl logs -n istio-ingress -l app=istio-ingressgateway -f
```

## Cleanup

To destroy all resources and avoid unnecessary AWS charges:

```bash
# Option 1: Using Terraform
terraform destroy

# Option 2: Using provided script
../destroy-all.sh
```

**⚠️ Warning**: This will delete:

- EKS cluster
- VPC and all subnets
- NAT gateway
- Security groups
- All Kubernetes resources

## Cost Estimation

Approximate monthly costs (us-west-2):

- EKS Cluster: $73
- EC2 Instances (2x m5.large): ~$140
- NAT Gateway: ~$32
- Load Balancer: ~$16
- **Total: ~$260/month** (before data transfer)

## Best Practices Implemented

✅ **Modular Terraform** - Separated by concern (cluster, vpc, istio)
✅ **Local Variables** - Centralized configuration management
✅ **Version Pinning** - Specific provider and chart versions
✅ **Tagging** - Consistent tags across all resources
✅ **Security Groups** - Explicit security rules for Istio
✅ **Namespaces** - Proper namespace isolation for Istio
✅ **Dependencies** - Explicit `depends_on` relationships
✅ **Multi-AZ** - High availability across availability zones

## Next Steps

After deployment, you can:

1. **Deploy sample applications** - Test Istio routing and traffic management
2. **Configure virtual services** - Define advanced routing policies
3. **Set up monitoring** - Add Prometheus and Grafana for observability
4. **Implement policies** - Define authorization policies for mTLS
5. **Configure ingress** - Create Gateway and VirtualService resources

## Resources

- [Istio Official Documentation](https://istio.io/latest/docs/)
- [AWS EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [Terraform AWS EKS Module](https://registry.terraform.io/modules/terraform-aws-modules/eks/aws/latest)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

## Support

For issues or questions:

1. Check the [Istio documentation](https://istio.io/)
2. Review [AWS EKS troubleshooting](https://docs.aws.amazon.com/eks/latest/userguide/troubleshooting.html)
3. Check Terraform logs: `TF_LOG=DEBUG terraform apply`
4. Inspect Kubernetes resources: `kubectl describe <resource>`

## License

This project is open source and available under the MIT License.

---

**Last Updated:** February 15, 2026
**Istio Version:** 1.20.2
**Kubernetes Version:** 1.30
**Terraform Version:** >= 1.0
