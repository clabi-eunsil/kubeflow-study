# 3. Kubeflow 설치 구조와 배포 방식

Kubeflow 설치는 단일 binary를 실행하는 방식이 아니다.  
Community Distribution, 개별 subproject, vendor packaged distribution 중 무엇을 설치하느냐에 따라 dependency, namespace, CRD, 인증, gateway 구조가 달라진다.

이 문서는 2026-07-09 기준 Kubeflow 공식 문서와 `kubeflow/community-distribution` 저장소를 바탕으로 작성했다.  
Kubeflow Community Distribution release, Kubernetes 지원 version, dependency manifest, image tag, packaged distribution 정책은 바뀔 수 있으므로 실습 전 [references.md](references.md)의 공식 문서를 다시 확인한다.

## 학습 목표

- Kubeflow 설치 방식이 하나가 아니라는 점을 이해한다.
- Community Distribution, standalone subproject, vendor packaged distribution의 차이를 구분한다.
- Kubeflow 설치에서 자주 등장하는 dependency를 파악한다.
- manifest, Kustomize, release branch, component version 관계를 이해한다.
- 설치 전 cluster resource와 기본 상태를 점검한다.
- 설치 후 어떤 namespace, CRD, pod, service를 확인해야 하는지 체크리스트를 만든다.

## 추천 진행 순서

1. [../../GLOSSARY.md](../../GLOSSARY.md)에서 `Kustomize`, `CRD`, `Controller`, `Namespace`, `Gateway`, `OIDC`, `Dex`, `cert-manager`, `Istio` 용어를 먼저 훑는다.
2. [설치 방식 세 가지](#설치-방식-세-가지)를 읽고 이번 스터디가 어떤 경로를 기본으로 삼는지 확인한다.
3. [Community Distribution 구조](#community-distribution-구조)를 읽고 release branch와 manifest 구조를 이해한다.
4. [학습 포인트와 파일 안내](#학습-포인트와-파일-안내)를 보고 스크립트 역할을 확인한다.
5. [실습 1. cluster 준비 상태 확인](#실습-1-cluster-준비-상태-확인)을 실행한다.
6. [실습 2. Community Distribution manifest 내려받기](#실습-2-community-distribution-manifest-내려받기)를 실행한다.
7. [실습 3. manifest 구조 읽기](#실습-3-manifest-구조-읽기)에서 설치 전 확인할 항목을 정리한다.
8. [실습 마무리](#실습-마무리)에 따라 결과와 다음 결정 사항을 기록한다.

## 설치 방식 세 가지

Kubeflow 공식 설치 문서는 크게 세 경로를 제시한다.

| 방식 | 의미 | 장점 | 주의할 점 |
| --- | --- | --- | --- |
| Standalone subproject | Pipelines, Trainer, Katib, Notebooks 같은 subproject를 개별 설치한다. | 필요한 기능만 골라 기존 platform에 붙이기 좋다. | 전체 Kubeflow Dashboard/Profile 경험과 다를 수 있다. component 간 version 조합을 직접 봐야 한다. |
| Kubeflow Community Distribution | Kubeflow community가 제공하는 통합 distribution release를 설치한다. | Kubeflow 전체 그림을 학습하기 좋고 공식 release 흐름을 따라갈 수 있다. | dependency와 resource 요구량이 크다. local cluster에서는 host resource 부족이 쉽게 난다. |
| Vendor packaged distribution | Canonical, Azure, Nutanix, Red Hat 등 maintainer가 packaging한 distribution을 쓴다. | 특정 cloud/Kubernetes 환경에 맞춘 설치와 지원을 기대할 수 있다. | vendor별 version, 인증, storage, upgrade 정책이 다르다. Kubeflow community가 특정 distribution을 인증하거나 보증하는 것은 아니다. |

이 스터디의 기본 경로는 **Kubeflow Community Distribution 구조를 먼저 읽고, 필요한 경우 local cluster 또는 별도 test cluster에 설치**하는 것이다. Chapter 3에서는 설치 명령을 바로 실행하기보다 manifest 구조와 dependency를 보는 데 집중한다.

## Community Distribution 구조

2026-07-09 기준 Kubeflow 공식 설치 문서는 stable/conservative experience를 원하면 `kubeflow/community-distribution`의 latest stable release를 권장한다. 현재 공식 문서에서 안내하는 release는 `v26.03.1`이다.

개념적으로는 아래 관계로 이해하면 된다.

```text
community-distribution release branch
  -> dependency manifests
  -> Kubeflow component manifests
  -> kustomize build/apply
  -> Kubernetes CRD, controller, deployment, service
```

설치 manifest를 읽을 때는 아래 질문을 던진다.

- 어떤 namespace가 만들어지는가?
- 어떤 CRD가 먼저 설치되는가?
- controller deployment는 어느 namespace에 뜨는가?
- Dashboard, Profiles, Notebooks, Pipelines, Katib, Trainer, Model Registry가 각각 어떤 manifest 경로에 있는가?
- Istio, cert-manager, Dex/OIDC, oauth2-proxy, Gateway 같은 dependency가 포함되는가?
- storage class, object store, secret, PVC는 기본값으로 무엇을 기대하는가?
- local cluster에서 CPU/memory가 충분한가?

## 설치 전 dependency 관점

Kubeflow는 Kubernetes 위에 올라가지만, Kubernetes만 있으면 모든 기능이 바로 되는 것은 아니다.

| 영역 | 역할 | 확인 포인트 |
| --- | --- | --- |
| cert-manager | webhook, serving certificate, TLS certificate 관리에 쓰일 수 있다. | CRD와 controller pod 상태 |
| Istio / Gateway | Dashboard, Pipelines UI, KServe endpoint 등 traffic 진입 경로와 연결된다. | namespace, gateway, virtual service, ingress gateway |
| Dex / OIDC | 사용자 인증과 login flow에 관여한다. | issuer URL, client, callback URL, secret |
| oauth2-proxy | Dashboard 앞단 인증 proxy로 쓰일 수 있다. | cookie secret, upstream, redirect URL |
| Kubeflow Profile controller | 사용자별 Profile과 namespace 구성을 만든다. | Profile CRD, controller pod, namespace 생성 |
| Object store | Pipeline artifact, model artifact 저장에 필요하다. | MinIO/S3 endpoint, bucket, credential secret |
| Metadata DB | Pipeline run, artifact, lineage metadata를 저장한다. | DB pod/service, migration, persistence |

Chapter 3에서는 이 dependency를 "이름만 아는 상태"에서 "어느 namespace/resource로 확인하는지 아는 상태"로 바꾸는 것이 목표다.

## manifest, Kustomize, release의 관계

Kubeflow 설치 자료에서 `manifests`, `kustomization.yaml`, `base`, `overlay`가 반복해서 나온다.

| 용어 | 의미 | 확인 명령 |
| --- | --- | --- |
| manifest | Kubernetes resource YAML 파일 | `find . -name '*.yaml'` |
| Kustomize base | 공통 resource 묶음 | `find . -name kustomization.yaml` |
| Kustomize overlay | base에 환경별 patch를 얹은 묶음 | `kubectl kustomize <path>` |
| release branch/tag | 특정 시점의 manifest와 version 조합 | `git branch -a`, `git tag` |

설치 전에는 `kubectl apply`보다 `kubectl kustomize` 또는 `kustomize build`로 생성될 resource를 먼저 보는 습관을 들인다.

## 학습 포인트와 파일 안내

| 파일 | 역할 |
| --- | --- |
| [scripts/01_check_cluster_readiness.sh](scripts/01_check_cluster_readiness.sh) | Kubeflow 설치 전 cluster 기본 상태, node resource, storage class, 기존 Kubeflow CRD 여부를 확인한다. |
| [scripts/02_fetch_community_distribution.sh](scripts/02_fetch_community_distribution.sh) | `kubeflow/community-distribution` release를 `external/` 아래로 내려받는다. |
| [scripts/03_inspect_manifests.sh](scripts/03_inspect_manifests.sh) | 내려받은 manifest에서 `kustomization.yaml`, namespace, CRD 후보를 훑는다. |
| [templates/lab-notes.md](templates/lab-notes.md) | 설치 구조 조사 결과를 남기는 기록 템플릿이다. |

## 실습 1. cluster 준비 상태 확인

Chapter 2에서 만든 kind cluster를 사용한다면 먼저 context를 확인한다.

```bash
kubectl config current-context
kubectl get nodes -o wide
```

준비 상태 점검:

```bash
cd ~/study/kubeflow/chapters/03-installation-structure
bash scripts/01_check_cluster_readiness.sh
```

확인할 것:

- 실습 cluster가 맞는가?
- node가 `Ready`인가?
- allocatable CPU/memory가 Kubeflow 설치 실습에 충분해 보이는가?
- default storage class가 있는가?
- 이미 Kubeflow 관련 CRD가 설치되어 있지는 않은가?

local cluster resource가 부족하면 Chapter 3은 manifest 조사까지만 하고, 실제 설치는 더 큰 VM 또는 cloud test cluster에서 진행한다.

## 실습 2. Community Distribution manifest 내려받기

기본 release는 `v26.03.1`이다. 변경하고 싶으면 `KUBEFLOW_DISTRIBUTION_REF` 환경 변수를 사용한다.

```bash
cd ~/study/kubeflow/chapters/03-installation-structure
bash scripts/02_fetch_community_distribution.sh
```

다른 ref 예시:

```bash
KUBEFLOW_DISTRIBUTION_REF=v1.11.0 bash scripts/02_fetch_community_distribution.sh
```

이 스크립트는 GitHub에서 source archive를 내려받아 `external/community-distribution/<ref>/` 아래에 푼다. 네트워크가 막혀 있으면 공식 GitHub repository를 브라우저에서 확인하고 lab notes에 "다운로드 실패"와 error message를 남긴다.

## 실습 3. manifest 구조 읽기

```bash
bash scripts/03_inspect_manifests.sh
```

확인할 것:

- repository 최상위 파일
- `kustomization.yaml` 위치
- namespace manifest 후보
- CRD manifest 후보
- `cert-manager`, `istio`, `dex`, `oauth2-proxy`, `pipeline`, `notebook`, `katib`, `trainer`, `profile` 문자열이 등장하는 경로

직접 더 찾아보고 싶으면 아래 명령어를 사용한다.

```bash
find external/community-distribution -name kustomization.yaml | sort
find external/community-distribution -type f -name '*.yaml' | wc -l
grep -R "kind: CustomResourceDefinition" external/community-distribution | head
grep -R "kind: Namespace" external/community-distribution | head
```

## 실습 4. 설치 전에 resource 목록 미리 보기

실제 설치 경로는 release마다 다를 수 있다. `kustomization.yaml`이 있는 후보 경로를 찾은 뒤 아래처럼 build 결과를 파일로 저장해서 읽는다.

```bash
kubectl kustomize external/community-distribution/v26.03.1/<kustomize-path> > /tmp/kubeflow-rendered.yaml
grep -E '^kind: |^  name: ' /tmp/kubeflow-rendered.yaml | head -n 80
```

주의:

- 이 명령은 manifest를 render만 하고 cluster에는 적용하지 않는다.
- `<kustomize-path>`는 실제 release 구조를 보고 바꾼다.
- `kubectl apply -k`는 Chapter 3에서 바로 실행하지 않는다. 설치 결정과 resource 여유를 먼저 확인한다.

## 설치 후 확인 체크리스트

나중에 실제 설치를 실행하면 아래 순서로 확인한다.

```bash
kubectl get namespaces
kubectl get crd | grep -E 'kubeflow|katib|pipeline|notebook|trainer|serving|spark'
kubectl get pods -A
kubectl get svc -A
kubectl get ingress,gateway,virtualservice -A
kubectl get profile -A
```

중점 확인:

- dependency namespace의 pod가 먼저 안정화되는가?
- Kubeflow component controller가 `Running` 상태인가?
- webhook 관련 pod와 certificate 문제가 없는가?
- Dashboard 진입점이 어떤 service/gateway로 노출되는가?
- Profile CRD와 기본 user namespace가 생성되는가?

## 실습 기록 예시

[templates/lab-notes.md](templates/lab-notes.md)를 복사해서 `results/` 또는 개인 노트에 기록한다.

```text
날짜: 2026-07-09
조사한 distribution: Kubeflow Community Distribution
release/ref: v26.03.1
cluster: kind-kubeflow-study
node 상태:
storage class:
manifest 다운로드 결과:
주요 dependency:
설치 전 blocker:
다음 결정:
```

## 자주 발생하는 문제

### 설치 문서와 repository 구조가 다르다

공식 문서의 latest stable release와 repository branch/tag가 바뀌었을 수 있다.

확인:

```bash
git ls-remote --heads --tags https://github.com/kubeflow/community-distribution.git | grep -E 'v26.03|v1.11|v1.10'
```

해결 방향:

- [references.md](references.md)의 공식 문서를 다시 확인한다.
- 기준일을 갱신하고, README의 release/ref를 실제 문서 기준으로 수정한다.
- 설치 명령을 과거 블로그나 비공식 문서에서 가져오지 않는다.

### local cluster resource가 부족하다

증상:

- pod가 `Pending` 상태로 오래 머문다.
- `Insufficient cpu`, `Insufficient memory` event가 보인다.
- image pull과 startup이 지나치게 느리다.

확인:

```bash
kubectl describe nodes
kubectl get events -A --sort-by=.lastTimestamp | tail -n 40
```

해결 방향:

- kind/minikube VM resource를 늘린다.
- 불필요한 local workload를 지운다.
- 실제 Kubeflow 설치는 더 큰 test cluster에서 진행한다.
- Chapter 3은 manifest 조사만 완료하고 Chapter 4 실습 전 설치 환경을 다시 결정한다.

### 인증 관련 component가 헷갈린다

Dex, OIDC, oauth2-proxy, Istio/Gateway는 모두 "접속"과 관련 있어 보이지만 역할이 다르다.

짧게 구분하면:

- Dex/OIDC: 사용자가 누구인지 확인하는 인증 provider 흐름
- oauth2-proxy: web app 앞에서 login/session을 처리하는 proxy
- Istio/Gateway: traffic이 cluster 안 service로 들어오는 network 경로
- Kubeflow Profile/RBAC: 인증된 사용자가 어떤 namespace/resource를 다룰 수 있는지 정하는 권한 모델

이 내용은 Chapter 4에서 Dashboard, Profile, Namespace와 함께 다시 연결한다.

## 실습 마무리

Chapter 3에서 cluster에 적용한 resource가 없다면 삭제할 것은 없다.  
sample app이나 이전 실습 리소스가 남아 있다면 필요에 따라 정리한다.

```bash
kubectl get namespaces
kubectl get pods -A
```

manifest archive를 지우고 싶으면 아래 경로를 삭제한다.

```bash
rm -rf external/community-distribution
```

마무리 기록:

- 어떤 설치 방식을 선택할지
- Community Distribution release/ref
- local cluster에서 실제 설치까지 진행할지
- 설치 전 blocker
- Chapter 4로 넘어가기 전에 Dashboard/Profile을 확인할 수 있는 Kubeflow 환경이 준비되어 있는지

Chapter 4에서는 설치된 Kubeflow 환경을 기준으로 Dashboard, Profile, Namespace, 권한 모델을 확인한다.
