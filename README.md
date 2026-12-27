# gitops

내 PC의 k3d 클러스터를 Argo CD로 관리하는 저장소.

```
helm install (bootstrap/argocd)  ── rootApps.*.enabled = true/false
 │
 ├─ platform (root) ─▶ platform/**/application.yaml
 │    ├─ db/           아직 없음
 │    ├─ monitoring/   tempo · grafana · opentelemetry-operator · otel-collector
 │    └─ network/      cert-manager
 │
 └─ app (root) ──────▶ app/**/application.yaml
      └─ demo/         실제 앱
```

- 새 앱·플랫폼은 폴더를 만들고 `application.yaml`을 넣어 push하면 끝이다. root는 고치지 않는다.
- root는 `application.yaml`만 읽는다. 실제 리소스는 각 앱의 `manifests/`에 두고 그 앱이 읽는다.

- `infra/terraform/`은 Argo CD가 읽지 않는다. Terraform으로 따로 적용한다. → [Azure 무료 범위 연습](infra/terraform/azure/README.md)

## 설치

```powershell
k3d cluster create otel-poc --servers 1 --agents 0 --no-lb --k3s-arg "--disable=traefik@server:0" --k3s-arg "--kubelet-arg=fail-cgroupv1=false@server:0" --wait
docker build -t demo-app:0.1 app/demo/src
k3d image import demo-app:0.1 -c otel-poc

helm dependency build bootstrap/argocd
# 1) Argo CD만 설치 (root는 false)
helm upgrade --install argocd bootstrap/argocd -n argocd --create-namespace --wait
# 2) root를 켠다 (true)
helm upgrade argocd bootstrap/argocd -n argocd -f bootstrap/argocd/values-root-on.yaml --wait
```

두 번에 나누는 이유: `Application`이라는 종류(CRD)를 1)에서 설치한다. 처음부터 켜면 클러스터가 아직 모르는 종류라서 설치가 실패한다.

하나만 끄려면 `--set rootApps.app.enabled=false`를 붙인다. root만 사라지고 하위 앱은 계속 떠 있다(finalizer를 두지 않았기 때문).

## 접속 (내 PC에서만)

```
브라우저 ─▶ 127.0.0.1:8081 ─▶ local-gateway 컨테이너 ─▶ 노드 30081 (NodePort Service) ─▶ Argo CD
브라우저 ─▶ 127.0.0.1:8082 ─▶ local-gateway 컨테이너 ─▶ 노드 30082 (NodePort Service) ─▶ Grafana
```

| 화면 | 주소 |
|---|---|
| Argo CD | http://argocd.localhost:8081 |
| Grafana | http://grafana.localhost:8082 |

Argo CD 계정은 `admin`이다. 비밀번호는 공개 저장소라 적지 않고, 클러스터의 `argocd-secret`에 해시로만 있다.

```powershell
docker run -d --name local-gateway --restart unless-stopped --network k3d-otel-poc -p 127.0.0.1:8081:8081 -p 127.0.0.1:8082:8082 --entrypoint sh alpine/socat -c "socat TCP-LISTEN:8081,fork,reuseaddr TCP:k3d-otel-poc-server-0:30081 & exec socat TCP-LISTEN:8082,fork,reuseaddr TCP:k3d-otel-poc-server-0:30082"
```

- `*.localhost`는 브라우저가 항상 내 PC로 연결하므로 hosts 파일을 고치지 않는다.
- 화면을 구분하는 것은 이름이 아니라 포트다. 이름만으로 구분하려면 Traefik 같은 Ingress가 필요하다.
