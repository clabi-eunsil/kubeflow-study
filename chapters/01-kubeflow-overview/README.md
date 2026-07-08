# 1. Kubeflow 전체 그림과 MLOps lifecycle

Kubeflow를 처음 만나면 가장 헷갈리는 점은 "이게 정확히 하나의 프로그램인가, 여러 도구 묶음인가?"이다.  
정답에 가까운 표현은 **Kubernetes 위에서 AI/ML lifecycle을 운영하기 위한 여러 subproject의 묶음**이다.

이 문서는 2026-07-08 기준 Kubeflow 공식 문서를 바탕으로 작성했다.  
Kubeflow subproject, distribution 구성, 설치 방식, API version은 바뀔 수 있으므로 실습 전 [references.md](references.md)의 공식 문서를 다시 확인한다.

## 학습 목표

- Kubeflow가 무엇이고, Kubernetes 위에서 왜 필요한지 이해한다.
- Kubeflow가 단일 제품이 아니라 여러 subproject의 조합이라는 점을 이해한다.
- AI lifecycle 단계와 Kubeflow 구성요소를 연결한다.
- Dashboard, Profile, Namespace, Notebook, Pipeline, Trainer, Katib, Model Registry, KServe의 큰 관계를 잡는다.
- Kubeflow를 처음 학습할 때 어떤 순서로 접근하면 좋은지 정리한다.
- Chapter 2 이후 실습을 위해 어떤 Kubernetes 기본기가 필요한지 확인한다.

## 추천 진행 순서

1. [../../GLOSSARY.md](../../GLOSSARY.md)에서 Kubeflow, CRD, Controller, Profile, Pipeline, Artifact, Trainer, Katib, Model Registry, KServe 용어를 먼저 훑는다.
2. [Kubeflow를 한 문장으로 말하면](#kubeflow를-한-문장으로-말하면)을 읽고 Kubeflow의 위치를 잡는다.
3. [왜 Kubernetes 위에서 ML을 돌릴까](#왜-kubernetes-위에서-ml을-돌릴까)를 읽고 Kubeflow가 해결하려는 문제를 이해한다.
4. [Kubeflow 전체 아키텍처](#kubeflow-전체-아키텍처)를 보며 각 구성요소의 관계를 익힌다.
5. [AI lifecycle과 Kubeflow 구성요소 매핑](#ai-lifecycle과-kubeflow-구성요소-매핑)을 읽고 각 도구가 어느 단계에 쓰이는지 정리한다.
6. [처음에는 이렇게 외우면 된다](#처음에는-이렇게-외우면-된다)를 보며 큰 그림을 말로 설명해 본다.
7. [작은 확인 실습](#작은-확인-실습)을 따라 하며 현재 환경에서 `kubectl`과 cluster 접근 가능 여부를 확인한다.
8. [실습 마무리](#실습-마무리)에 따라 결과를 기록한다.

## Kubeflow를 한 문장으로 말하면

Kubeflow는 **Kubernetes 위에서 ML 개발, 학습, 튜닝, 파이프라인, 모델 등록, 서빙을 연결하기 위한 AI platform 도구 모음**이다.

처음에는 아래처럼 이해하면 좋다.

```text
Kubernetes = container와 cluster resource를 안정적으로 실행하는 기반
Kubeflow   = 그 기반 위에서 ML 작업을 더 ML답게 선언하고 추적하는 도구 묶음
```

Kubernetes만 있어도 ML 모델을 학습하고 배포할 수는 있다.  
예를 들어 직접 `Pod`, `Job`, `Deployment`, `Service`, `PVC`, `Secret`을 만들면 된다.

하지만 ML 작업은 일반 web service보다 반복되는 패턴이 많다.

- Notebook 개발 환경이 필요하다.
- 학습 코드와 dependency를 container로 실행해야 한다.
- 학습 결과인 model artifact를 저장해야 한다.
- 여러 step을 pipeline으로 연결해야 한다.
- 실험별 parameter와 metric을 남겨야 한다.
- 더 좋은 hyperparameter를 찾아야 한다.
- 좋은 모델을 registry에 등록해야 한다.
- 등록한 모델을 serving endpoint로 배포해야 한다.
- 여러 사용자가 같은 cluster를 쓰면서 서로의 작업을 침범하지 않아야 한다.

Kubeflow는 이 반복 패턴을 Kubernetes-native 방식으로 다루게 해 준다.

## 왜 Kubernetes 위에서 ML을 돌릴까

ML workload는 개발 단계에서는 notebook처럼 보이지만, 운영으로 갈수록 distributed system 문제가 된다.

| ML에서 생기는 문제 | Kubernetes가 주는 기반 | Kubeflow가 더해 주는 ML 관점 |
| --- | --- | --- |
| 학습 code 실행 환경이 매번 달라진다. | Container image로 실행 환경을 고정한다. | Notebook image, pipeline component, training runtime으로 관리한다. |
| GPU/CPU/memory 같은 자원을 나눠 써야 한다. | Resource request/limit, scheduler로 배치한다. | Notebook, TrainJob, Pipeline step에서 ML workload별 resource를 선언한다. |
| 여러 사용자가 같은 cluster를 쓴다. | Namespace, RBAC로 격리한다. | Profile과 Dashboard로 사용자 workspace를 만든다. |
| 학습 결과 파일이 커지고 여러 단계에서 재사용된다. | PVC, object store, Secret을 사용할 수 있다. | Pipeline artifact, model registry, MinIO/S3 URI로 연결한다. |
| 학습, 평가, 배포가 수동으로 반복된다. | Job, CronJob, controller pattern을 제공한다. | Kubeflow Pipelines로 ML workflow를 실행하고 추적한다. |
| 모델을 API로 운영해야 한다. | Deployment, Service, Ingress/Gateway를 제공한다. | KServe로 model serving에 특화된 `InferenceService`를 선언한다. |

즉 Kubeflow는 Kubernetes를 숨기는 도구가 아니다.  
Kubeflow는 Kubernetes 위에 ML 전용 CRD, controller, UI, SDK를 얹어서 ML 작업을 더 직접적인 언어로 다루게 한다.

## Kubeflow 전체 아키텍처

아래 그림은 Chapter 1에서 기억해야 하는 가장 큰 관계다.

![Kubeflow AI lifecycle architecture](../../assets/diagrams/kubeflow-ai-lifecycle-architecture.svg)

그림은 모든 내부 component를 정확한 설치 단위로 그린 것이 아니라, 처음 학습할 때 필요한 관계를 단순화한 것이다.

| 번호 | 흐름 | 의미 |
| --- | --- | --- |
| 1 | User -> Dashboard | 사용자는 Kubeflow Central Dashboard를 통해 Notebook, Pipeline, Katib, Registry 같은 UI로 들어간다. |
| 2 | Dashboard -> Profile/Namespace | 사용자의 작업 공간은 보통 Profile과 namespace로 나뉜다. 이 경계가 Notebook, Pipeline run, Secret, PVC의 기본 격리 단위가 된다. |
| 3 | Profile/Namespace -> Notebook | 사용자는 자신의 namespace 안에 Notebook server를 만들고 code, dataset 탐색, pipeline 작성 작업을 시작한다. |
| 4 | Notebook -> Pipelines | Notebook 또는 local Python 환경에서 작성한 pipeline을 Kubeflow Pipelines에 제출한다. |
| 5 | Pipelines -> Object Store/Metadata | Pipeline step은 artifact를 object store에 저장하고, run/lineage 정보는 metadata로 남긴다. |
| 6 | Pipelines -> Trainer | Pipeline 안에서 학습 단계를 `TrainJob` 같은 training workload로 실행할 수 있다. |
| 7 | Trainer -> Model Registry | 학습이 끝나면 model artifact와 metric을 기준으로 모델 후보를 registry에 등록한다. |
| 8 | Katib -> Trainer/Pipelines | Katib는 여러 hyperparameter 조합을 trial로 만들고, 각 trial이 학습 job이나 pipeline step을 실행하게 한다. |
| 9 | Model Registry -> KServe | 운영에 올릴 모델 version을 골라 KServe `InferenceService`로 배포한다. |
| 10 | KServe -> Client | 외부 client 또는 application은 serving endpoint를 호출해 prediction이나 generation 결과를 받는다. |
| A | Kubernetes control plane | Kubeflow의 거의 모든 기능은 CRD와 controller pattern으로 동작한다. 사용자가 원하는 상태를 선언하면 controller가 Pod, Service, Job 등을 맞춘다. |
| B | Storage layer | PVC는 Notebook 작업 파일처럼 pod 가까이 붙는 저장소에, object store는 artifact/model처럼 workflow 간 공유되는 파일에 자주 쓴다. |

이 그림을 말로 바꾸면 이렇다.

```text
사용자는 Dashboard로 들어온다.
각 사용자는 Profile/Namespace 안에서 작업한다.
Notebook에서 코드를 만들고 Pipeline으로 자동화한다.
Pipeline은 학습, 평가, 등록 단계를 실행하고 artifact와 metadata를 남긴다.
Trainer는 학습 job을, Katib는 여러 학습 trial을 관리한다.
좋은 모델은 Model Registry에 등록하고, KServe로 serving한다.
이 모든 것은 Kubernetes CRD와 controller가 실제 Pod/Job/Service로 바꿔 실행한다.
```

## AI lifecycle과 Kubeflow 구성요소 매핑

Kubeflow 공식 Architecture 문서는 AI lifecycle을 여러 단계로 나누고, 각 단계에 맞는 Kubeflow subproject를 소개한다. Chapter 1에서는 아래 표 정도로 잡으면 충분하다.

| 단계 | 하는 일 | Kubeflow에서 볼 구성요소 | 처음 이해할 때의 비유 |
| --- | --- | --- | --- |
| Data Preparation | 원천 데이터를 학습 가능한 형태로 준비한다. | Spark Operator, Pipelines, Feast | 재료를 손질하는 단계 |
| Model Development | Notebook에서 모델 code, 전처리, 실험을 만든다. | Notebooks, Kubeflow SDK | 작업 책상 |
| Workflow Automation | 반복 가능한 ML workflow로 묶는다. | Kubeflow Pipelines | 실행 순서표와 자동 실행기 |
| Model Training | 실제 학습 job을 cluster 자원으로 실행한다. | Kubeflow Trainer, Pipeline step | 훈련장 |
| Model Optimization | hyperparameter와 구조를 바꿔 더 좋은 후보를 찾는다. | Katib | 실험 조합 탐색기 |
| Model Registry | 어떤 model version을 쓸지 기록하고 관리한다. | Kubeflow Hub / Model Registry | 모델 보관함과 이력표 |
| Model Serving | 모델을 API endpoint로 배포한다. | KServe, Models Web App | 모델을 서비스 창구로 내보내는 단계 |
| Monitoring & Feedback | 결과, metric, drift, error를 보고 다음 실험에 반영한다. | Prometheus/Grafana, logs, Pipelines metadata | 운영 일지와 개선 루프 |

중요한 점은 이 단계가 한 번만 도는 직선이 아니라는 것이다.

```text
개발 -> 학습 -> 평가 -> 등록 -> 배포 -> 관측 -> 다시 개발/학습
```

ML 시스템은 보통 이 루프를 계속 돈다. Kubeflow는 이 반복을 사람이 손으로 이어 붙이지 않고, cluster 위에서 추적 가능한 workflow로 만들기 위한 도구다.

## Kubeflow subproject 한 번에 보기

| 구성요소 | 한 줄 역할 | 주로 다룰 리소스/개념 | 자세히 볼 챕터 |
| --- | --- | --- | --- |
| Dashboard | Kubeflow의 중앙 UI | Profile, namespace, menu, web app | Chapter 4 |
| Notebooks | cluster 안 개발 환경 | Notebook server, image, PVC, resource | Chapter 5 |
| Pipelines | ML workflow 실행과 추적 | pipeline, component, run, artifact, metadata | Chapter 7-10 |
| Trainer | 학습 job 실행 | TrainJob, runtime, worker, distributed training | Chapter 11-12 |
| Katib | hyperparameter tuning | Experiment, Trial, objective, algorithm | Chapter 13 |
| Model Registry / Hub | 모델 version과 metadata 관리 | registered model, version, artifact URI | Chapter 14 |
| KServe | 모델 serving | InferenceService, ServingRuntime, predictor | Chapter 16 |
| Spark Operator | 대용량 데이터 처리 | SparkApplication, driver, executor | Chapter 17 |
| Kubeflow SDK | Python API로 workload 실행 | SDK client, Pythonic API | 여러 챕터에서 사용 |

KServe는 Kubeflow 공식 문서에서 ecosystem project로 분류되지만, 실제 학습에서는 Kubeflow의 모델 serving 단계와 거의 붙어서 다룬다.  
이미 `model-serving`에서 KServe를 학습했으므로, 이 스터디에서는 Kubeflow Pipeline/Registry 결과가 KServe 배포로 이어지는 관점에 초점을 둔다.

## Kubeflow와 MLflow는 어떻게 다를까

자세한 비교는 Chapter 15에서 다룬다. 지금은 아래 정도만 기억한다.

| 관점 | Kubeflow | MLflow |
| --- | --- | --- |
| 중심 문제 | Kubernetes 위에서 ML platform과 workflow를 운영 | experiment tracking, model packaging, model registry |
| 실행 위치 | Kubernetes cluster 중심 | local, VM, Databricks, Kubernetes 등 다양 |
| 강점 | Notebook, Pipeline, Training, Tuning, Serving을 cluster-native로 연결 | metric/parameter/artifact tracking과 간단한 model lifecycle 관리 |
| 저장소 | object store, metadata DB, Kubernetes resource가 함께 쓰임 | tracking backend store와 artifact store가 중심 |
| 같이 쓰는 방식 | Kubeflow Pipeline step 안에서 MLflow tracking을 남길 수 있음 | MLflow artifact/model URI를 Kubeflow Registry 또는 KServe 배포 흐름과 연결할 수 있음 |

짧게 말하면, Kubeflow는 **플랫폼과 실행 orchestration**에 가깝고, MLflow는 **실험 추적과 모델 관리 경험**에 강하다. 둘은 경쟁만 하는 관계가 아니라 함께 쓸 수 있다.

## 처음에는 이렇게 외우면 된다

Kubeflow를 처음 볼 때는 모든 CRD 이름을 외우려고 하면 금방 지친다.  
처음에는 아래 다섯 문장만 정확히 말할 수 있으면 된다.

1. Kubeflow는 Kubernetes 위에서 ML 작업을 실행하고 추적하는 도구 묶음이다.
2. 사용자는 Dashboard로 들어가고, Profile/Namespace 안에서 작업한다.
3. Notebook은 개발 공간이고, Pipeline은 반복 실행할 workflow다.
4. Trainer는 학습 job, Katib는 여러 학습 trial, Registry는 모델 version 기록을 맡는다.
5. KServe는 등록된 모델이나 artifact를 API endpoint로 배포하는 serving 계층이다.

## 작은 확인 실습

Chapter 1은 아직 Kubeflow를 설치하지 않아도 된다.  
대신 현재 machine에서 Kubernetes/Kubeflow 실습을 시작할 준비가 되어 있는지 확인한다.

### 1. kubectl 설치 확인

```bash
kubectl version --client
```

예상 확인 포인트:

- `kubectl` command가 존재하는가?
- client version이 출력되는가?

### 2. 현재 context 확인

```bash
kubectl config current-context
kubectl config get-contexts
```

예상 확인 포인트:

- 현재 어떤 cluster context를 보고 있는가?
- 실습용 cluster인지, 운영/공유 cluster인지 구분할 수 있는가?

### 3. cluster 접근 확인

```bash
kubectl cluster-info
kubectl get nodes
```

예상 확인 포인트:

- API server에 접근 가능한가?
- node가 Ready 상태인가?
- CPU-only cluster인지 GPU node가 있는 cluster인지 확인할 수 있는가?

### 4. Kubeflow 설치 여부 확인

Kubeflow가 아직 설치되지 않았다면 실패해도 괜찮다. Chapter 1에서는 "없다"는 사실을 확인하는 것도 결과다.

```bash
kubectl get namespaces
kubectl get crd | grep -E 'kubeflow|kserve|katib|notebook|pipeline|trainer|spark'
```

확인할 것:

- `kubeflow`, `kubeflow-user-example-com`, `istio-system`, `auth`, `cert-manager` 같은 namespace가 있는가?
- `notebooks.kubeflow.org`, `experiments.kubeflow.org`, `inferenceservices.serving.kserve.io` 같은 CRD가 있는가?
- 아무것도 없다면 Chapter 2-3에서 cluster와 Kubeflow 설치부터 진행하면 된다.

## 실습 기록 예시

아래 형식으로 `results/` 또는 개인 노트에 남긴다.

```text
날짜: 2026-07-08
환경: local machine / remote server / cloud shell
kubectl client version:
current context:
cluster type: kind / minikube / k3d / EKS / GKE / AKS / unknown
node 상태:
Kubeflow namespace 존재 여부:
Kubeflow 관련 CRD 존재 여부:
다음 단계:
```

예시:

```text
날짜: 2026-07-08
환경: local machine
kubectl client version: v1.31.x
current context: kind-kubeflow-study
cluster type: kind
node 상태: 1 node Ready
Kubeflow namespace 존재 여부: 아직 없음
Kubeflow 관련 CRD 존재 여부: 아직 없음
다음 단계: Chapter 2에서 kind/minikube 실습 cluster 준비
```

## 자주 헷갈리는 질문

### Kubeflow는 Kubernetes를 대체하나?

아니다. Kubeflow는 Kubernetes 위에서 동작한다.  
Kubeflow에서 Notebook server를 만들거나 Pipeline run을 실행해도, 실제로는 Kubernetes Pod, Job, Service, PVC 같은 리소스가 만들어진다.

### Kubeflow를 설치하면 KServe도 항상 같이 설치되나?

항상 그렇다고 가정하면 안 된다.  
Kubeflow는 subproject를 독립적으로 사용할 수 있고, distribution마다 포함 구성과 설치 방식이 다를 수 있다. 이 스터디에서는 KServe를 모델 serving 단계에서 함께 다루지만, 현재 cluster에 KServe CRD가 있는지는 실습 때 확인해야 한다.

### MinIO는 Kubeflow 자체인가?

MinIO는 Kubeflow 자체라기보다 S3-compatible object store다.  
Kubeflow Pipelines 같은 구성요소가 artifact 저장소로 object store를 필요로 할 수 있고, 로컬이나 온프레미스 실습에서는 MinIO가 그 역할을 맡는 경우가 많다.

### Notebook과 Pipeline은 어떤 관계인가?

Notebook은 사람이 코드를 탐색하고 만드는 개발 공간에 가깝다.  
Pipeline은 그 코드를 반복 가능하고 추적 가능한 workflow로 만든 것이다. 처음에는 Notebook에서 실험하고, 반복할 가치가 생기면 Pipeline으로 옮긴다고 생각하면 쉽다.

### Pipeline과 Trainer는 겹치나?

일부는 겹쳐 보일 수 있다.  
Pipeline은 여러 단계를 연결하는 workflow이고, Trainer는 학습 job 자체를 잘 실행하기 위한 도구다. Pipeline 안의 한 step이 Trainer를 호출해 학습 job을 실행할 수 있다.

## 실습 마무리

Chapter 1에서는 실행 중인 server나 container를 만들지 않는다. 그래도 아래는 확인하고 넘어간다.

- `kubectl`이 어떤 cluster context를 보고 있는지 기록했다.
- Kubeflow가 설치되어 있는지, 아직 없는지 확인했다.
- Kubernetes 기본 리소스와 Kubeflow 구성요소의 관계를 말로 설명할 수 있다.
- Chapter 2에서 local cluster를 새로 만들지, 이미 있는 cluster를 쓸지 결정했다.
- 모르는 용어는 [../../GLOSSARY.md](../../GLOSSARY.md)에 추가할 후보로 표시했다.

## 다음 단계

다음 챕터에서는 Kubeflow 실습을 위한 local Kubernetes 환경을 준비한다.  
이때 `kind`, `minikube`, `k3d` 중 어떤 도구를 쓸지 비교하고, Kubeflow 설치에 필요한 resource와 networking/storage 조건을 먼저 확인한다.
