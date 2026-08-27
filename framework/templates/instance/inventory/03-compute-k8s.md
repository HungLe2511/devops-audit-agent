# 03 — Compute: Kubernetes

> **Purpose:** Cluster(s) Kubernetes: phiên bản, node, workload theo namespace,
> service/ingress, storage, RBAC ở mức tổng quan.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** `bash scripts/checks/k8s_survey.sh` → `logs/raw/k8s/`.
> Read-only (`get`/`describe`). **Không** lấy nội dung Secret. Ghi rõ `kube-context` đã dùng.

## Clusters / contexts

| Context | Server version | Distro (kubeadm/EKS/GKE/k3s/…) | #nodes | run_id |
|---|---|---|---|---|
| _?_ | | | | |

## Nodes

| Node | Roles | Version | OS / runtime | Capacity (cpu/mem) | Trạng thái | Nguồn |
|---|---|---|---|---|---|---|
| _?_ | | | | | | |

## Namespaces & workloads

| Namespace | Deploy/STS/DS | Pod running / mong đợi | Ghi chú | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Services / Ingress

| Namespace | Name | Type | Cluster/External IP | Host(s) | Nguồn |
|---|---|---|---|---|---|
| _?_ | | | | | |

## Storage

| StorageClass | Provisioner | Default? | #PVC dùng | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Pods không khoẻ

| Namespace | Pod | Phase / Reason | Nguồn |
|---|---|---|---|
| _(chưa có dữ liệu)_ | | | |

## Open questions

- [ ] CNI nào? có NetworkPolicy được áp dụng thật không?
- [ ] Có ResourceQuota / LimitRange không, hay pod chạy không giới hạn?
- [ ] Ingress controller là gì, TLS/cert quản lý ra sao? → `05-networking.md`
- [ ] Có PodDisruptionBudget cho workload trọng yếu không?
- [ ] ClusterRoleBinding nào gán `cluster-admin` rộng rãi? → `risks.md`
- [ ] Backup cho etcd / PV? → `07-dependencies-map.md`

## Links

- Exposure ra ngoài: [05-networking.md](05-networking.md)
- GitOps / manifest nguồn: [06-iac-cicd.md](06-iac-cicd.md)
