# RustFS for monitoring

This optional tenant stores only the Thanos and Loki buckets. Install the operator, generate secrets, review `tenant.example.yaml` and apply it. Set an appropriate StorageClass, volume size and resources. The example uses one server and one PVC; it is not application-level HA. No public ingress is configured. Back up the tenant's credentials and data outside the cluster and test restoration.

```bash
./deployments/rustfs/install-operator.sh
./deployments/rustfs/create-secrets.sh
kubectl apply -f deployments/rustfs/tenant.example.yaml
```
