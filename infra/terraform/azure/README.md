# Azure Terraform (무료 범위 연습용)

아직 Azure에 적용하지 않았다. 코드와 검증만 있다.

| 리소스 | 기본값 | 요금 |
|---|---|---|
| 리소스 그룹 · VNet · 서브넷 · NSG | 만든다 | 만들어 두기만 해서는 없음 |
| VM (`Standard_B2ats_v2`) + P6 64GB 디스크 | `create_vm = false` | 신규 고객 12개월 동안 월 750시간까지 무료 대상 |
| 공인 IP | `create_public_ip = false` | 요금이 나올 수 있어 따로 켠다 |

- 12개월 무료는 Azure를 처음 쓰는 고객만 받는다. 무료 체험 후 30일 안에 종량제로 바꿔야 이어진다. 조건은 바뀔 수 있으니 [공식 목록](https://azure.microsoft.com/en-us/pricing/free-services/)을 먼저 본다.
- 종량제로 바꾸면 무료 범위를 넘은 만큼 청구된다. **예산 알림을 먼저 만든다.** 알림은 알려 줄 뿐 사용을 멈추지는 않는다.
- AKS는 관리 부분만 무료이고 노드 VM은 요금이 나온다. 쿠버네티스 연습은 로컬 k3d로 한다.

## 지금 되는 것: 계정 없이 검증

```powershell
docker run --rm -v "${PWD}/infra/terraform/azure/dev:/w" -w /w hashicorp/terraform:1.17.3 init
docker run --rm -v "${PWD}/infra/terraform/azure/dev:/w" -w /w hashicorp/terraform:1.17.3 test
```

PR과 main push 때 GitHub Actions(`terraform-check`)가 형식·문법·테스트를 확인한다. Azure에는 접속하지 않는다.

## 계정을 만든 뒤

1. 예산 알림을 만든다.
2. state를 둘 Blob 저장소를 만들고 `backend "azurerm"`을 추가한다. GitHub Actions에서 실행하면 매번 새 컴퓨터라 state를 밖에 둬야 한다.
3. GitHub Actions가 비밀번호 없이 로그인하도록 OIDC를 연결한다. 공개 저장소이므로 키를 저장하지 않는다.
4. PR에서 `plan`을 보고, main에 합쳐지면 승인 후 `apply`한다.

```
PR ─▶ fmt · validate · test · plan ─▶ 리뷰 ─▶ main ─▶ 승인 ─▶ apply ─▶ Azure
```

다 쓰면 `terraform destroy`로 지운다. `.tfstate`와 `.tfvars`는 git에 올리지 않는다.
