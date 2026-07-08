# Glossary

Kubeflow 스터디 전체 용어집이다.  
Kubeflow는 여러 Kubernetes-native 구성요소가 함께 움직이는 플랫폼이므로, 용어를 외우기보다 "어떤 리소스가 어떤 리소스를 만들고, 어느 단계에서 쓰이는지"를 함께 정리한다.

## 관리 방식

- `Chapter`: 이 용어를 처음 다루는 단원
- `Category`: 용어가 속한 지식 영역
- `Tags`: 나중에 검색하기 좋은 키워드

## Category Index

| Category | 설명 |
| --- | --- |
| Kubeflow Basics | Kubeflow의 목적, 배포 형태, 전체 구조 |
| Kubernetes Foundation | Kubeflow를 이해하기 위해 필요한 Kubernetes 기본 리소스 |
| User Interface | Dashboard, Web App, Notebook UI처럼 사용자가 접속하는 화면 |
| Multi-tenancy | 사용자, namespace, Profile, 권한 격리 |
| Development Environment | Notebook, image, PVC처럼 개발 환경을 구성하는 요소 |
| Workflow & Pipelines | Kubeflow Pipelines, component, run, artifact, metadata |
| Storage & Artifacts | PVC, object store, MinIO, S3 URI, model artifact |
| Training | Trainer, TrainJob, distributed training, framework runtime |
| Optimization | Katib, hyperparameter tuning, trial, objective |
| Model Registry | Model Registry, Model Catalog, model version, lineage |
| Serving | KServe, InferenceService, ServingRuntime, predictor |
| Operations | 설치, 관측성, 로그, 장애 대응, 업그레이드 |
| Ecosystem | KServe, Feast, Elyra처럼 Kubeflow와 함께 쓰이는 주변 프로젝트 |

## Terms

| Term | 한국어/의미 | Category | Tags | Chapter | 설명 |
| --- | --- | --- | --- | --- | --- |
| Kubeflow | 쿠브플로우 | Kubeflow Basics | kubeflow, mlops, ai-platform | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes 위에서 AI/ML lifecycle을 구성하기 위한 open source 프로젝트 묶음. Notebook, Pipeline, Training, Tuning, Registry, Serving 같은 기능을 Kubernetes-native 방식으로 다룬다. |
| AI Platform | AI 플랫폼 | Kubeflow Basics | platform, lifecycle, mlops | [01](chapters/01-kubeflow-overview/README.md) | 데이터 준비, 개발, 학습, 튜닝, 모델 등록, 배포, 관측을 팀 단위로 반복할 수 있게 해 주는 기반 시스템 |
| MLOps | Machine Learning Operations | Kubeflow Basics | mlops, operations, lifecycle | [01](chapters/01-kubeflow-overview/README.md) | ML 모델을 실험에서 운영까지 안정적으로 옮기고 반복 개선하기 위한 프로세스와 도구 체계 |
| AI Lifecycle | AI 생명주기 | Kubeflow Basics | lifecycle, workflow | [01](chapters/01-kubeflow-overview/README.md) | 데이터 준비, 모델 개발, 학습, 최적화, 등록, 서빙, 모니터링으로 이어지는 반복 흐름 |
| Kubeflow Subproject | Kubeflow 하위 프로젝트 | Kubeflow Basics | subproject, component | [01](chapters/01-kubeflow-overview/README.md) | Kubeflow를 구성하는 독립 프로젝트. 예: Notebooks, Pipelines, Trainer, Katib, Hub/Model Registry, Dashboard |
| Kubeflow Community Distribution | Kubeflow Community Distribution, KCD | Kubeflow Basics | distribution, install, kcd | [01](chapters/01-kubeflow-overview/README.md) | 여러 Kubeflow subproject와 integration을 vendor-neutral reference package로 배포하는 community-maintained distribution |
| Packaged Distribution | 패키지형 배포판 | Kubeflow Basics | vendor, distribution | [01](chapters/01-kubeflow-overview/README.md) | 특정 vendor나 환경에 맞춰 Kubeflow 구성요소와 추가 기능, 지원 정책을 묶어 제공하는 배포판 |
| Kubernetes | 쿠버네티스 | Kubernetes Foundation | kubernetes, cluster | [01](chapters/01-kubeflow-overview/README.md) | containerized workload를 배포, 확장, 관리하는 플랫폼. Kubeflow는 Kubernetes 위에 설치되어 동작한다. |
| Cluster | 클러스터 | Kubernetes Foundation | cluster, nodes | [01](chapters/01-kubeflow-overview/README.md) | 여러 node와 Kubernetes control plane이 묶인 실행 환경. Kubeflow의 모든 Pod와 CRD는 cluster 안에서 동작한다. |
| Namespace | 네임스페이스 | Kubernetes Foundation | namespace, isolation | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes 리소스를 논리적으로 나누는 단위. Kubeflow에서는 사용자나 team workspace를 구분하는 기본 경계로 자주 쓰인다. |
| Pod | 파드 | Kubernetes Foundation | pod, workload | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes에서 container를 실행하는 가장 작은 배포 단위. Notebook server, pipeline step, training worker, model server가 결국 Pod로 실행된다. |
| Service | 서비스 | Kubernetes Foundation | service, network | [01](chapters/01-kubeflow-overview/README.md) | Pod 집합에 안정적인 network endpoint를 붙이는 Kubernetes 리소스 |
| Custom Resource Definition | CRD, 사용자 정의 리소스 정의 | Kubernetes Foundation | crd, api-extension | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes API에 새로운 리소스 종류를 추가하는 방법. Kubeflow는 `Notebook`, `Experiment`, `TrainJob`, `InferenceService` 같은 리소스를 CRD로 제공한다. |
| Controller | 컨트롤러 | Kubernetes Foundation | controller, reconcile | [01](chapters/01-kubeflow-overview/README.md) | 사용자가 선언한 원하는 상태를 보고 실제 cluster 상태를 맞추는 프로그램. Kubeflow controller가 CRD를 읽고 Pod, Service, Job 등을 만든다. |
| Reconcile | 조정 루프 | Kubernetes Foundation | controller, desired-state | [01](chapters/01-kubeflow-overview/README.md) | controller가 원하는 상태와 실제 상태를 비교하고 필요한 작업을 반복 수행하는 동작 |
| Kubeflow Dashboard | Kubeflow 대시보드 | User Interface | dashboard, ui, central-dash | [01](chapters/01-kubeflow-overview/README.md) | Kubeflow 구성요소 UI로 들어가는 중앙 화면. Notebook, Pipeline, Katib, Model Registry 같은 기능으로 이동하는 사용자 진입점 역할을 한다. |
| Profile | 프로파일 | Multi-tenancy | profile, user, namespace | [01](chapters/01-kubeflow-overview/README.md) | Kubeflow에서 사용자 또는 team workspace를 나타내는 리소스. 보통 namespace와 권한 구성을 함께 만든다. |
| Multi-user Isolation | 다중 사용자 격리 | Multi-tenancy | multi-user, isolation, rbac | [01](chapters/01-kubeflow-overview/README.md) | 여러 사용자가 같은 Kubeflow cluster를 쓰면서 각자의 namespace, 권한, 리소스를 분리해 사용하는 구조 |
| Notebook Server | 노트북 서버 | Development Environment | notebook, jupyter, vscode | [01](chapters/01-kubeflow-overview/README.md) | Kubeflow Notebooks가 cluster 안에 띄우는 개발 환경. Jupyter, VS Code, RStudio 같은 UI를 Pod로 실행한다. |
| PersistentVolumeClaim | PVC, 영구 볼륨 요청 | Storage & Artifacts | pvc, volume, notebook | [01](chapters/01-kubeflow-overview/README.md) | Pod가 재시작되어도 남아야 하는 파일을 저장하기 위해 요청하는 Kubernetes storage 리소스 |
| Object Store | 오브젝트 스토어 | Storage & Artifacts | object-store, s3, artifacts | [01](chapters/01-kubeflow-overview/README.md) | pipeline artifact, model artifact, dataset 같은 파일 묶음을 URI 단위로 저장하는 저장소. S3, GCS, MinIO 등이 대표적이다. |
| MinIO | 미니오 | Storage & Artifacts | minio, s3-compatible | [01](chapters/01-kubeflow-overview/README.md) | S3-compatible object store. 로컬/온프레미스 Kubeflow 실습에서 pipeline artifact 저장소로 자주 사용한다. |
| Kubeflow Pipelines | KFP, Kubeflow Pipelines | Workflow & Pipelines | pipelines, workflow, kfp | [01](chapters/01-kubeflow-overview/README.md) | ML workflow를 component와 pipeline으로 정의하고, 실행 결과와 artifact를 추적하는 Kubeflow subproject |
| Pipeline | 파이프라인 | Workflow & Pipelines | pipeline, dag, workflow | [01](chapters/01-kubeflow-overview/README.md) | 데이터 준비, 학습, 평가, 등록 같은 단계를 순서 있는 graph로 연결한 workflow |
| Component | 컴포넌트 | Workflow & Pipelines | component, step, container | [01](chapters/01-kubeflow-overview/README.md) | Pipeline 안의 재사용 가능한 작업 단위. 보통 container나 Python function 형태로 정의한다. |
| Run | 실행 기록 | Workflow & Pipelines | run, execution | [01](chapters/01-kubeflow-overview/README.md) | Pipeline을 특정 parameter로 한 번 실행한 기록 |
| Artifact | 아티팩트 | Storage & Artifacts | artifact, dataset, model | [01](chapters/01-kubeflow-overview/README.md) | Pipeline step이나 training job이 만들고 다음 단계로 넘기는 파일/결과물. dataset, model, metric report 등이 될 수 있다. |
| Metadata | 메타데이터 | Workflow & Pipelines | metadata, lineage | [01](chapters/01-kubeflow-overview/README.md) | 어떤 run이 어떤 input으로 어떤 artifact를 만들었는지 설명하는 기록 |
| Kubeflow Trainer | Kubeflow Trainer | Training | trainer, trainjob, training | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes 위에서 ML training job과 distributed training을 실행하기 위한 Kubeflow subproject |
| TrainJob | 학습 작업 리소스 | Training | trainjob, job, training | [01](chapters/01-kubeflow-overview/README.md) | Kubeflow Trainer에서 학습 실행을 선언하는 리소스. framework, runtime, worker 수, resource 등을 담는다. |
| Distributed Training | 분산 학습 | Training | distributed, gpu, workers | [01](chapters/01-kubeflow-overview/README.md) | 여러 Pod, node, GPU가 하나의 학습 작업을 나누어 처리하는 방식 |
| Katib | 카티브 | Optimization | katib, hpo, automl | [01](chapters/01-kubeflow-overview/README.md) | Hyperparameter tuning, early stopping, neural architecture search를 위한 Kubeflow subproject |
| Experiment | 실험 | Optimization | experiment, katib, hpo | [01](chapters/01-kubeflow-overview/README.md) | Katib에서 tuning 목표, 탐색 공간, algorithm, trial template을 묶은 최상위 리소스 |
| Trial | 트라이얼 | Optimization | trial, katib, candidate | [01](chapters/01-kubeflow-overview/README.md) | Katib가 제안한 hyperparameter 조합 하나를 실제 학습 job으로 실행한 단위 |
| Model Registry | 모델 레지스트리 | Model Registry | registry, model-version | [01](chapters/01-kubeflow-overview/README.md) | 학습된 모델, version, artifact URI, metadata를 등록하고 배포 후보를 관리하는 저장소 |
| Kubeflow Hub | Kubeflow Hub | Model Registry | hub, catalog, registry | [01](chapters/01-kubeflow-overview/README.md) | Kubeflow 문서에서 Model Registry를 확장해 model catalog와 registry 기능을 설명하는 subproject 이름 |
| Model Version | 모델 버전 | Model Registry | version, registry | [01](chapters/01-kubeflow-overview/README.md) | 같은 model name 아래에서 학습 조건, artifact, metric이 다른 모델 후보를 구분하는 단위 |
| KServe | 케이서브 | Serving | kserve, serving, inference | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes 위에서 model serving을 선언적으로 관리하는 ecosystem project. Kubeflow와 함께 모델 배포 단계에 자주 사용한다. |
| InferenceService | 추론 서비스 리소스 | Serving | inferenceservice, kserve | [01](chapters/01-kubeflow-overview/README.md) | KServe에서 모델 serving endpoint를 선언하는 핵심 CRD |
| ServingRuntime | 서빙 런타임 | Serving | runtime, kserve | [01](chapters/01-kubeflow-overview/README.md) | 특정 model format을 어떤 container로 serving할지 정의하는 KServe 리소스 |
| Predictor | 예측 컴포넌트 | Serving | predictor, inference | [01](chapters/01-kubeflow-overview/README.md) | KServe에서 실제 inference를 수행하는 component |
| Spark Operator | Spark Operator | Workflow & Pipelines | spark, data-processing | [01](chapters/01-kubeflow-overview/README.md) | Kubernetes 위에서 SparkApplication을 실행하고 관리하는 Kubeflow subproject |
| Feast | 피스트 | Ecosystem | feature-store, feast | [01](chapters/01-kubeflow-overview/README.md) | Feature Store ecosystem project. online/offline feature를 관리해 training과 serving 단계의 feature 일관성을 돕는다. |
| Elyra | 엘이라 | Ecosystem | notebook, pipeline | [01](chapters/01-kubeflow-overview/README.md) | Notebook 기반 workflow authoring을 돕는 Kubeflow ecosystem project |
