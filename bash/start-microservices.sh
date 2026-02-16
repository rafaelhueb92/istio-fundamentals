kubectl create namespace workshop
kubectl label namespace workshop istio-injection=enabled

helm install mesh-basic ../manifests/microservices -n workshop