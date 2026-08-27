#!/usr/bin/env bash
# k8s_survey.sh — khảo sát cluster Kubernetes qua kubectl.
# Read-only: chỉ `get` / `describe` / `api-resources` / `version` / `top`.
# KHÔNG `apply/delete/patch/edit/scale/drain/cordon/exec/port-forward`.
# KHÔNG lấy nội dung Secret (chỉ liệt kê tên + type).
#
# Dùng: KUBECONFIG=... bash framework/scripts/checks/k8s_survey.sh   (instance qua .audit-current / AUDIT_ROOT)
# Context hiện tại quyết định cluster nào bị khảo sát — kiểm tra trước khi chạy.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

banner "kubernetes survey"

# --- client + preflight ----------------------------------------------------
run_check k8s client-version   kubectl version --client -o yaml

K8S_OK=0
if command -v kubectl >/dev/null 2>&1; then
  ctx=$(kubectl config current-context 2>/dev/null || echo "<none>")
  echo "  context = ${ctx}" >&2
  mkdir -p "${RAW_DIR}/k8s"
  if kubectl cluster-info >/dev/null 2>&1; then
    K8S_OK=1
  else
    err=$(kubectl cluster-info 2>&1 >/dev/null || true)
    printf 'context: %s\n%s\n' "$ctx" "$err" > "${RAW_DIR}/k8s/preflight.txt"
    log_check k8s preflight error "kubectl cluster-info" "${RAW_DIR}/k8s/preflight.txt" \
      "không kết nối được cluster (context=${ctx}) — bỏ qua các check cần API server"
  fi
fi

if [ "$K8S_OK" -eq 0 ]; then
  echo "Không có cluster truy cập được — dừng ở đây. Xem findings/gaps.md." >&2
  exit 0
fi

# --- cluster / context ---------------------------------------------------
run_check k8s current-context  kubectl config current-context
run_check k8s cluster-info     kubectl cluster-info
run_check k8s server-version   kubectl version -o yaml
run_check k8s api-resources    kubectl api-resources -o wide

# --- topology --------------------------------------------------------------
run_check k8s nodes            kubectl get nodes -o wide
run_check k8s nodes-describe   kubectl describe nodes
run_check k8s namespaces       kubectl get ns --show-labels

# --- workloads (mọi namespace) ------------------------------------------
run_check k8s pods             kubectl get pods -A -o wide
run_check k8s deployments      kubectl get deploy -A -o wide
run_check k8s statefulsets     kubectl get sts -A -o wide
run_check k8s daemonsets       kubectl get ds -A -o wide
run_check k8s cronjobs         kubectl get cronjob,job -A
run_check k8s not-running      kubectl get pods -A --field-selector=status.phase!=Running

# --- networking ----------------------------------------------------------
run_check k8s services         kubectl get svc -A -o wide
run_check k8s endpoints        kubectl get endpoints -A
run_check k8s ingress          kubectl get ingress -A -o wide
run_check k8s ingressclass     kubectl get ingressclass
run_check k8s netpol           kubectl get networkpolicy -A

# --- storage -----------------------------------------------------------
run_check k8s storageclasses   kubectl get storageclass
run_check k8s pv               kubectl get pv
run_check k8s pvc              kubectl get pvc -A

# --- config & policy --------------------------------------------------
run_check k8s configmaps       kubectl get configmap -A
run_check k8s secrets-list     kubectl get secret -A            # CHỈ tên + type, không -o yaml
run_check k8s resourcequota    kubectl get resourcequota,limitrange -A
run_check k8s crds             kubectl get crd
run_check k8s pdb              kubectl get pdb -A
run_check k8s hpa              kubectl get hpa -A

# --- RBAC ------------------------------------------------------------
run_check k8s clusterroles     kubectl get clusterrole
run_check k8s clusterrolebind  kubectl get clusterrolebinding
run_check k8s serviceaccounts  kubectl get sa -A

# --- sức khoẻ ------------------------------------------------------
run_check k8s events           kubectl get events -A --sort-by=.lastTimestamp
run_check k8s top-nodes        kubectl top nodes
run_check k8s top-pods         kubectl top pods -A
run_check k8s componentstatus  kubectl get componentstatuses

echo >&2
echo "Xong. layer2 synthesizer: đọc \$AUDIT_ROOT/logs/raw/k8s/ → inventory/03-compute-k8s.md" >&2
