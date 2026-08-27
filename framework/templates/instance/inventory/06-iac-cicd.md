# 06 — IaC & CI/CD

> **Purpose:** Hạ tầng được định nghĩa/triển khai bằng code ở mức nào: repo IaC,
> pipeline build/deploy, nơi giữ state, cơ chế release & rollback.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** hỏi người dùng về repo; đọc dấu vết trên host (`/etc`, systemd unit có
> comment "managed by Ansible/Terraform", label `app.kubernetes.io/managed-by`,
> annotation Argo/Flux, `.github/workflows`, `.gitlab-ci.yml`). Không clone repo private
> nếu chưa được phép.

## Infrastructure-as-Code

| Công cụ | Repo / vị trí | Phạm vi quản lý | State backend | Nguồn |
|---|---|---|---|---|
| _? (Terraform/Pulumi/CloudFormation)_ | | | | |
| _? (Ansible/Chef/Salt)_ | | | | |

## Có bao nhiêu phần là "code hoá"?

| Thành phần | Do IaC quản lý | Sửa tay / snowflake | Bằng chứng |
|---|---|---|---|
| _?_ | | | |

## CI/CD pipelines

| Pipeline | Nền tảng | Trigger | Bước chính | Deploy tới | Nguồn |
|---|---|---|---|---|---|
| _? (GH Actions/GitLab CI/Jenkins/…)_ | | | | | |

## Deploy / release

| Khía cạnh | Hiện trạng | Nguồn |
|---|---|---|
| Chiến lược (rolling/blue-green/canary) | _?_ | |
| Cách rollback | _?_ | |
| Ai được deploy prod | _?_ | |
| Artifact registry | _?_ | |

## GitOps (nếu k8s)

| Controller | Repo theo dõi | Sync tự động? | Nguồn |
|---|---|---|---|
| _? (Argo CD / Flux)_ | | | |

## Open questions

- [ ] Terraform state để ở đâu, có lock + backup + hạn chế truy cập không? → `risks.md`
- [ ] Có "drift" giữa code và thực tế không?
- [ ] Secret trong pipeline quản lý thế nào (vault / OIDC / biến CI)?
- [ ] Build có pin phiên bản base image / dependency không?
- [ ] Có ai có thể deploy prod mà không qua review?

## Links

- Cái được triển khai: [02](02-compute-docker.md) / [03](03-compute-k8s.md)
- Quyết định về tooling: [../findings/decisions.md](../findings/decisions.md)
