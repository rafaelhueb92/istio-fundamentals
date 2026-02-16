kubectl delete -f sleep.yaml -n sample
kubectl delete -f helloworld.yaml -n sample

rm -rf *.yaml

kubectl delete namespace sample