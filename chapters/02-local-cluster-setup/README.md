# 2. 로컬 Kubernetes 실습 환경 준비

Kubeflow 실습은 결국 Kubernetes cluster 위에서 확인해야 한다.  
Chapter 2의 목표는 Kubeflow를 설치하기 전에 `kubectl`, local cluster, namespace, pod, service, ingress/gateway 확인 흐름을 몸에 익히는 것이다.

이 문서는 2026-07-09 기준 Kubernetes, kind, minikube 공식 문서를 바탕으로 작성했다.  
Kubernetes version, kind node image, minikube driver, Kubeflow 설치 요구사항은 바뀔 수 있으므로 실습 전 [references.md](references.md)의 공식 문서를 다시 확인한다.

## 학습 목표

- Kubeflow 실습에 필요한 local Kubernetes 도구를 확인한다.
- `kind`와 `minikube` 중 어떤 환경으로 실습할지 선택한다.
- local cluster를 만들고 삭제하는 기본 흐름을 익힌다.
- namespace, pod, deployment, service, ingress/gateway, storage class 상태를 확인한다.
- CRD, controller, operator, service account, RBAC가 Kubeflow에서 왜 중요한지 복습한다.
- CPU-only 실습과 GPU 실습의 요구사항을 분리해 기록한다.

## 추천 진행 순서

1. [../../GLOSSARY.md](../../GLOSSARY.md)에서 `Pod`, `Namespace`, `Service`, `Ingress`, `Gateway API`, `CRD`, `Controller`, `Operator`, `ServiceAccount`, `RBAC` 용어를 먼저 훑는다.
2. [로컬 실습 도구 선택](#로컬-실습-도구-선택)을 읽고 `kind` 또는 `minikube` 중 하나를 고른다.
3. [학습 포인트와 파일 안내](#학습-포인트와-파일-안내)를 보고 실습 파일의 역할을 확인한다.
4. [실습 1. 도구 확인](#실습-1-도구-확인)부터 순서대로 실행한다.
5. [실습 5. Kubernetes 기본 리소스 확인](#실습-5-kubernetes-기본-리소스-확인)에서 Kubeflow 설치 전에 필요한 관찰 습관을 만든다.
6. [실습 마무리](#실습-마무리)에 따라 cluster 삭제 여부와 결과를 기록한다.

## 로컬 실습 도구 선택

Kubeflow 전체 설치는 resource를 많이 쓴다. 이 챕터에서는 설치 자체보다 "cluster를 안전하게 만들고 관찰하는 방법"이 중요하다.

| 도구 | 추천 상황 | 장점 | 주의할 점 |
| --- | --- | --- | --- |
| `kind` | 빠르게 만들고 지우는 학습 cluster가 필요할 때 | Docker container 안에 Kubernetes node를 띄우므로 반복 실습이 편하다. | host에 Docker 또는 호환 container runtime이 필요하다. LoadBalancer/Ingress는 별도 설정이 필요할 수 있다. |
| `minikube` | VM/container driver, addon, dashboard 등 local Kubernetes 기능을 폭넓게 써 보고 싶을 때 | driver 선택과 addon이 다양하다. | driver별 동작이 다르고 resource 사용량이 커질 수 있다. |

이 스터디의 기본 경로는 `kind`다. Kubeflow 설치 챕터에서도 manifest와 controller 상태를 반복해서 확인할 것이므로, cluster를 쉽게 재생성할 수 있는 쪽이 학습에 유리하다.

## CPU-only와 GPU 실습 분리

Chapter 2-10은 대부분 CPU-only로 진행할 수 있다. Notebook, Pipelines, artifact, metadata 흐름을 익히는 데는 GPU가 필수는 아니다.

GPU가 필요한 실습은 Chapter 11 이후 학습 job, distributed training, serving 성능 확인에서 분리한다. GPU 실습 전에는 아래 항목을 별도로 확인한다.

- GPU node 존재 여부
- NVIDIA driver와 container runtime 설정
- NVIDIA device plugin 설치 여부
- `nvidia.com/gpu` resource가 node capacity에 보이는지 여부
- Kubeflow Notebook, Trainer, KServe에서 GPU request를 어떻게 선언할지

확인 명령어:

```bash
kubectl describe nodes | grep -E 'nvidia.com/gpu|Capacity|Allocatable' -A5
kubectl get pods -A | grep -E 'nvidia|gpu'
```

GPU가 없으면 이 결과가 비어 있어도 정상이다.

## Kubeflow 전에 복습할 Kubernetes 개념

| 개념 | Kubeflow에서 중요한 이유 | 확인 명령어 |
| --- | --- | --- |
| Namespace | Profile, Notebook, Pipeline run, Secret, PVC의 격리 단위가 된다. | `kubectl get namespaces` |
| ServiceAccount | Pipeline step, Notebook, controller가 Kubernetes API를 호출할 때 사용한다. | `kubectl get serviceaccount -A` |
| RBAC | 사용자와 workload가 어떤 resource를 읽고 쓸 수 있는지 결정한다. | `kubectl get role,rolebinding -A` |
| CRD | Kubeflow의 Notebook, Pipeline, Katib, Trainer 같은 custom resource의 기반이다. | `kubectl get crd` |
| Controller | 원하는 상태를 실제 Pod, Job, Service로 맞추는 reconcile loop를 실행한다. | `kubectl get pods -A` |
| StorageClass | Notebook PVC와 pipeline artifact 저장 구조를 이해할 때 필요하다. | `kubectl get storageclass` |
| Ingress/Gateway | Dashboard, Pipelines UI, KServe endpoint 접근 경로와 연결된다. | `kubectl get ingress,gateway -A` |

## 학습 포인트와 파일 안내

| 파일 | 역할 |
| --- | --- |
| [scripts/01_check_tools.sh](scripts/01_check_tools.sh) | `kubectl`, `kind`, `minikube`, `docker` 등 local 도구 설치 여부를 확인한다. |
| [scripts/02_create_kind_cluster.sh](scripts/02_create_kind_cluster.sh) | `kubeflow-study`라는 kind cluster를 만든다. 이미 있으면 상태만 보여 준다. |
| [scripts/03_inspect_cluster.sh](scripts/03_inspect_cluster.sh) | node, namespace, storage class, service account, RBAC, CRD, ingress/gateway 상태를 한 번에 확인한다. |
| [scripts/04_cleanup_kind_cluster.sh](scripts/04_cleanup_kind_cluster.sh) | 실습 cluster를 삭제한다. 삭제 전 확인 메시지를 요구한다. |
| [manifests/sample-app.yaml](manifests/sample-app.yaml) | namespace, deployment, service를 직접 적용하고 관찰하기 위한 작은 sample app이다. |

## 실습 1. 도구 확인

```bash
cd ~/study/kubeflow/chapters/02-local-cluster-setup
bash scripts/01_check_tools.sh
```

예상 확인 포인트:

- `kubectl version --client`가 출력되는가?
- `kind version` 또는 `minikube version` 중 하나 이상이 출력되는가?
- `docker version`이 동작하는가?
- `kubectl kustomize --help`가 동작하는가?

`kind`가 없다면 공식 Quick Start의 설치 방법을 확인한다. `minikube`를 선택한다면 minikube 공식 start 문서를 기준으로 설치한다.

## 실습 2. kind cluster 생성

```bash
cd ~/study/kubeflow/chapters/02-local-cluster-setup
bash scripts/02_create_kind_cluster.sh
```

생성 후 확인:

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl cluster-info
```

예상 결과:

- current context가 `kind-kubeflow-study`로 보인다.
- node 1개가 `Ready` 상태다.
- control plane endpoint가 출력된다.

## 실습 3. cluster 기본 상태 점검

```bash
bash scripts/03_inspect_cluster.sh
```

중점적으로 볼 것:

- `kube-system` namespace의 core component pod가 `Running` 또는 `Completed`인지
- default `StorageClass`가 있는지
- 아직 Kubeflow 관련 CRD가 없는지
- `Ingress` 또는 `Gateway` resource가 비어 있는지

Kubeflow 설치 전 cluster라면 Kubeflow 관련 CRD가 없는 것이 정상이다.

## 실습 4. sample app 배포

```bash
kubectl apply -f manifests/sample-app.yaml
kubectl -n kubeflow-study wait --for=condition=available deployment/hello-kubernetes --timeout=120s
kubectl -n kubeflow-study get all
```

service endpoint를 local에서 확인한다.

```bash
kubectl -n kubeflow-study port-forward svc/hello-kubernetes 8080:80
```

다른 터미널에서 확인한다.

```bash
curl http://127.0.0.1:8080
```

예상 결과:

```text
hello from kubeflow chapter 2
```

이 실습은 Kubeflow 설치가 아니라 Kubernetes 기본 resource 관찰용이다.  
Chapter 4 이후 Dashboard, Notebook, Pipeline UI에 접근할 때도 `Service`, `Ingress/Gateway`, `port-forward`를 비슷한 방식으로 보게 된다.

## 실습 5. Kubernetes 기본 리소스 확인

sample app이 떠 있는 상태에서 아래 명령어를 실행한다.

```bash
kubectl get namespace kubeflow-study
kubectl -n kubeflow-study get deployment,pod,service,endpoints
kubectl -n kubeflow-study describe deployment hello-kubernetes
kubectl -n kubeflow-study logs deploy/hello-kubernetes
kubectl get events -n kubeflow-study --sort-by=.lastTimestamp
```

확인할 것:

- `Deployment`가 ReplicaSet과 Pod를 만든다.
- `Service`가 Pod label selector로 endpoint를 찾는다.
- `describe`에는 image, condition, event가 함께 나온다.
- `logs`는 container stdout을 보여 준다.
- event는 scheduling, image pull, readiness 문제를 찾는 출발점이다.

## 실습 6. minikube 대안 경로

`kind` 대신 `minikube`를 쓰려면 아래 흐름으로 진행한다.

```bash
minikube start --profile kubeflow-study
kubectl config use-context kubeflow-study
kubectl get nodes -o wide
kubectl apply -f manifests/sample-app.yaml
kubectl -n kubeflow-study port-forward svc/hello-kubernetes 8080:80
```

정리:

```bash
minikube delete --profile kubeflow-study
```

minikube driver와 Kubernetes version은 host 환경마다 달라질 수 있다. 실습 기록에 `minikube profile list`, `minikube status --profile kubeflow-study` 결과를 함께 남긴다.

## 실습 기록 예시

아래 내용을 `results/` 또는 개인 노트에 남긴다.

```text
날짜: 2026-07-09
환경: local machine
OS:
container runtime: Docker / Podman / unknown
cluster tool: kind / minikube
kubectl client version:
cluster Kubernetes version:
current context:
node 상태:
default StorageClass:
Ingress/Gateway resource:
Kubeflow 관련 CRD:
sample app 확인 결과:
GPU resource 확인 결과:
다음 단계:
```

예시:

```text
날짜: 2026-07-09
환경: local machine
container runtime: Docker
cluster tool: kind
kubectl client version: v1.36.x
cluster Kubernetes version: kind node image 기준
current context: kind-kubeflow-study
node 상태: 1 node Ready
default StorageClass: standard
Ingress/Gateway resource: 아직 없음
Kubeflow 관련 CRD: 아직 없음
sample app 확인 결과: curl http://127.0.0.1:8080 -> hello from kubeflow chapter 2
GPU resource 확인 결과: 없음
다음 단계: Chapter 3에서 Kubeflow 설치 manifest 구조 확인
```

## 자주 발생하는 문제

### Docker daemon에 접근할 수 없다

증상:

```text
Cannot connect to the Docker daemon
```

확인:

```bash
docker version
docker ps
```

해결 방향:

- Docker Desktop 또는 Docker Engine이 실행 중인지 확인한다.
- Linux에서는 현재 사용자가 docker group 권한을 갖는지 확인한다.
- remote server에서는 rootless Docker, Podman, containerd 환경인지 확인하고 `kind` 공식 문서의 provider 설정을 다시 본다.

### kubectl context가 다른 cluster를 보고 있다

확인:

```bash
kubectl config current-context
kubectl config get-contexts
```

해결:

```bash
kubectl config use-context kind-kubeflow-study
```

실습 cluster가 아닌 운영/공유 cluster를 보고 있다면 `kubectl apply`와 `kubectl delete`를 실행하지 않는다.

### image pull이 오래 걸린다

확인:

```bash
kubectl -n kubeflow-study describe pod -l app=hello-kubernetes
kubectl get events -n kubeflow-study --sort-by=.lastTimestamp
```

해결 방향:

- 네트워크 접근, registry 차단, proxy 설정을 확인한다.
- 같은 image로 다시 실행하면 local cache 덕분에 빨라질 수 있다.
- Kubeflow 설치 때도 image pull 문제가 자주 나오므로 event와 pod 상태를 읽는 습관을 만든다.

## 실습 마무리

sample app만 지우고 cluster는 남기려면 아래 명령어를 실행한다.

```bash
kubectl delete -f manifests/sample-app.yaml
kubectl get namespaces
```

cluster까지 삭제하려면 아래 스크립트를 실행한다.

```bash
bash scripts/04_cleanup_kind_cluster.sh
```

마무리 확인:

```bash
kind get clusters
kubectl config get-contexts
```

남길 기록:

- cluster를 삭제했는지, Chapter 3 실습을 위해 유지했는지
- sample app response 확인 결과
- 실패한 명령어와 error message
- host resource 부족, image pull, context 혼동 같은 이슈

Chapter 3에서는 이 cluster 위에 Kubeflow를 바로 설치하기보다, 먼저 Kubeflow Community Distribution의 manifest 구조와 dependency를 확인한다.
