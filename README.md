# Kubeflow Study Roadmap

이 문서는 Kubeflow를 처음부터 실습 중심으로 익히기 위한 학습 로드맵이다.
각 항목은 공부하면서 체크하고, `실습`이 표시된 항목은 직접 실행 결과나 메모를 남기는 것을 목표로 한다.

Kubeflow subproject, 설치 방식, 지원 Kubernetes version, image tag, API version, vendor distribution 정책은 바뀔 수 있으므로 챕터를 작성하거나 고칠 때 공식 문서를 다시 확인한다.

## 진행 상태 표시

- `[ ]` 아직 시작하지 않음
- `[x]` 완료
- `실습` 직접 실행, 배포, 관측, 비교, 정리가 필요한 항목

## 파일 관리 방식

이 스터디는 루트 README를 전체 지도와 진도표로 사용하고, 실제 학습 자료와 실습 파일은 `chapters/` 아래 단원별 폴더에 둔다.

추천 구조:

```text
kubeflow/
├── Agent.md
├── README.md
├── GLOSSARY.md
├── assets/
│   ├── diagrams/
│   └── external/
├── chapters/
│   ├── 01-kubeflow-overview/
│   │   ├── README.md
│   │   ├── references.md
│   │   ├── scripts/
│   │   └── manifests/
│   ├── 02-local-cluster-setup/
│   ├── 03-dashboard-profiles/
│   └── ...
├── shared/
│   ├── manifests/
│   ├── scripts/
│   └── notebooks/
└── results/
    ├── runs/
    ├── screenshots/
    └── troubleshooting/
```

관리 규칙:

- `chapters/NN-topic/README.md`: 해당 단원의 학습 순서와 핵심 개념
- `GLOSSARY.md`: Kubeflow, Kubernetes, MLOps 용어집
- `chapters/NN-topic/references.md`: 공식 문서와 근거 URL. 문서가 많을 때만 분리
- `chapters/NN-topic/scripts/`: 실행 가능한 실습 스크립트
- `chapters/NN-topic/manifests/`: Kubernetes YAML, Kustomize overlay, sample resource
- `chapters/NN-topic/notebooks/`: Notebook 기반 실습이 필요한 경우
- `assets/diagrams/`: 직접 만든 학습용 그림
- `results/`: pipeline run, benchmark, screenshot, error log, 실습 기록
- 루트 `README.md`는 너무 길어지지 않게 체크리스트와 링크 중심으로 유지

## 학습 방향

Kubeflow는 Kubernetes 위에서 AI/ML lifecycle을 다루는 여러 subproject의 묶음이다. 따라서 한 번에 모든 기능을 설치하고 외우기보다, Kubernetes 위에서 어떤 문제가 생기고 Kubeflow의 각 구성요소가 그 문제를 어떻게 나누어 해결하는지 순서대로 학습한다.

권장 흐름:

1. Kubeflow의 전체 그림과 Kubernetes 기반 실행 모델을 먼저 이해한다.
2. Dashboard, Profile, Namespace, Volume, Notebook으로 사용자 작업 환경을 만든다.
3. Kubeflow Pipelines로 workflow, artifact, metadata, object store 흐름을 익힌다.
4. Trainer와 Katib로 학습 job, 분산 학습, hyperparameter tuning을 다룬다.
5. Model Registry, Model Catalog, MLflow의 역할 차이를 비교한다.
6. KServe와 기존 `model-serving` 학습 내용을 연결해 모델 배포와 운영을 학습한다.
7. 인증, 권한, observability, backup, upgrade, troubleshooting까지 운영 관점으로 마무리한다.

## 실행 환경 원칙

Kubeflow 실습은 Kubernetes cluster 상태가 학습의 기준이다. Python만으로 끝나는 챕터가 아니면 host `.venv`보다 cluster, namespace, CRD, storage class, object store, ingress/gateway 설정을 우선 기록한다.

Python SDK를 쓰는 챕터는 챕터별 `.venv`를 만든다.

```bash
cd ~/study/kubeflow/chapters/06-pipelines-sdk-basics
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Kubernetes 실습은 최소한 아래 정보를 기록한다.

- Kubernetes distribution과 version: `kind`, `minikube`, `k3d`, EKS, GKE, AKS 등
- Kubeflow distribution과 version: Kubeflow Community Distribution 또는 vendor distribution
- 설치 방식: manifests, Helm, packaged distribution 등
- Ingress/Gateway, auth, storage class, default namespace
- MinIO 또는 S3-compatible object store endpoint와 bucket
- GPU node, NVIDIA device plugin, runtime class가 필요한지 여부

## 자료 생성 현황

- [x] [1. Kubeflow 전체 그림과 MLOps lifecycle](chapters/01-kubeflow-overview/README.md)
- [x] [2. 로컬 Kubernetes 실습 환경 준비](chapters/02-local-cluster-setup/README.md)
- [x] [3. Kubeflow 설치 구조와 배포 방식](chapters/03-installation-structure/README.md)
- [ ] 4. Dashboard, Profile, Namespace, 권한 모델
- [ ] 5. Notebooks와 개발 환경
- [ ] 6. Volume, Object Store, MinIO, artifact 저장 구조
- [ ] 7. Kubeflow Pipelines 입문
- [ ] 8. Kubeflow Pipelines SDK와 component 작성
- [ ] 9. Pipeline artifact, metadata, cache, 재현성
- [ ] 10. Pipeline 운영: schedule, recurring run, API, multi-user isolation
- [ ] 11. Kubeflow Trainer와 학습 job
- [ ] 12. 분산 학습: PyTorch, XGBoost, DeepSpeed, scheduling
- [ ] 13. Katib로 hyperparameter tuning
- [ ] 14. Model Registry, Model Catalog, Kubeflow Hub
- [ ] 15. MLflow와 Kubeflow의 차이와 연동
- [ ] 16. KServe와 Kubeflow 모델 서빙
- [ ] 17. Spark Operator와 데이터 처리 workflow
- [ ] 18. GenAI/LLM workflow와 Kubeflow
- [ ] 19. 관측성, 로그, metrics, troubleshooting
- [ ] 20. 보안, 인증, 권한, 멀티테넌시
- [ ] 21. 백업, 업그레이드, 운영 체크리스트
- [ ] 22. 최종 미니 프로젝트: end-to-end ML platform

## 1. Kubeflow 전체 그림과 MLOps lifecycle

- [ ] Kubeflow가 AI platform on Kubernetes에서 맡는 역할 이해
- [ ] Kubeflow subproject와 ecosystem 구분: Dashboard, Notebooks, Pipelines, Trainer, Katib, Model Registry/Hub, KServe, Spark Operator, Kale, Feast, Elyra
- [ ] ML lifecycle 단계별 도구 매핑: 개발, 실험, 학습, 튜닝, registry, 배포, 관측
- [ ] Kubeflow Community Distribution, vendor distribution, 개별 subproject 설치 차이 이해
- [ ] 실습: 공식 문서 기준으로 현재 설치 가능한 구성요소 표 작성

자료: [chapters/01-kubeflow-overview/README.md](chapters/01-kubeflow-overview/README.md)

## 2. 로컬 Kubernetes 실습 환경 준비

- [ ] `kubectl`, `kustomize`, `kind` 또는 `minikube` 기본 사용법 확인
- [ ] CRD, controller, operator, namespace, service account, RBAC 개념 복습
- [ ] CPU-only 실습과 GPU 실습을 분리해 환경 요구사항 정리
- [ ] 실습: local cluster 생성과 삭제
- [ ] 실습: namespace, pod, service, ingress/gateway 상태 확인
- [ ] 실습 마무리: cluster 삭제 또는 실습 상태 기록

자료: [chapters/02-local-cluster-setup/README.md](chapters/02-local-cluster-setup/README.md)

## 3. Kubeflow 설치 구조와 배포 방식

- [ ] Kubeflow Community Distribution 설치 구조 이해
- [ ] manifests, Kustomize, distribution release, component version 관계 이해
- [ ] Istio, cert-manager, Dex/OIDC, ingress/gateway, storage dependency 확인
- [ ] 설치 전 cluster resource 요구사항 정리
- [ ] 실습: 설치 manifest 검토
- [ ] 실습: Kubeflow namespace와 주요 pod 상태 확인
- [ ] 실습 마무리: 설치 로그, 버전, 문제 해결 기록

자료: [chapters/03-installation-structure/README.md](chapters/03-installation-structure/README.md)

## 4. Dashboard, Profile, Namespace, 권한 모델

- [ ] Central Dashboard가 제공하는 사용자 진입점 이해
- [ ] Profile과 namespace 기반 사용자 격리 이해
- [ ] service account, role, rolebinding, authorization policy 관계 정리
- [ ] multi-user isolation의 장점과 한계 이해
- [ ] 실습: Dashboard 접속
- [ ] 실습: Profile 생성과 namespace resource 확인
- [ ] 실습: 사용자별 Notebook/Pipeline 접근 범위 확인

자료: `chapters/04-dashboard-profiles/README.md`

## 5. Notebooks와 개발 환경

- [ ] Kubeflow Notebooks와 일반 Jupyter/VS Code server 차이 이해
- [ ] notebook server image, PVC, resource request, GPU request 설정 학습
- [ ] Notebook 안에서 Kubernetes resource를 제출하는 흐름 이해
- [ ] 실습: Notebook server 생성
- [ ] 실습: PVC mount와 package 설치 확인
- [ ] 실습: Notebook에서 간단한 학습 code 실행
- [ ] 실습 마무리: Notebook server 중지, PVC 정리 여부 결정

자료: `chapters/05-notebooks/README.md`

## 6. Volume, Object Store, MinIO, artifact 저장 구조

- [ ] PVC와 object store의 역할 차이 이해
- [ ] MinIO가 S3-compatible object store로 쓰이는 이유 이해
- [ ] Pipeline root, artifact bucket, access key, secret, endpoint 설정 학습
- [ ] artifact, dataset, model weight, log, metadata의 저장 위치 구분
- [ ] 실습: MinIO bucket과 credential 확인
- [ ] 실습: Notebook 또는 script에서 object upload/download
- [ ] 실습: Pipeline run artifact가 object store에 남는지 확인

자료: `chapters/06-storage-minio-artifacts/README.md`

## 7. Kubeflow Pipelines 입문

- [ ] pipeline, component, task, run, experiment, recurring run 개념 이해
- [ ] KFP v2 DSL과 IR YAML 컴파일 흐름 학습
- [ ] Pipelines UI와 Python SDK 역할 구분
- [ ] 실습: hello-world pipeline 작성
- [ ] 실습: compile 후 UI/API로 run 생성
- [ ] 실습: run graph, log, artifact 확인
- [ ] 실습 마무리: run 결과와 생성 파일 정리

자료: `chapters/07-pipelines-intro/README.md`

## 8. Kubeflow Pipelines SDK와 component 작성

- [ ] lightweight Python component 작성 방식 이해
- [ ] container component와 containerized Python component 차이 이해
- [ ] input/output parameter와 artifact type 학습
- [ ] base image, dependency, reproducibility 관리 방법 정리
- [ ] 실습: Python function component 작성
- [ ] 실습: custom container component 작성
- [ ] 실습: pipeline parameter를 바꿔 여러 run 비교

자료: `chapters/08-pipelines-sdk-components/README.md`

## 9. Pipeline artifact, metadata, cache, 재현성

- [ ] ML Metadata가 run, artifact, lineage를 추적하는 방식 이해
- [ ] cache hit/miss 조건과 재실행 전략 이해
- [ ] dataset/model artifact를 pipeline 단계 간 전달하는 방법 학습
- [ ] 실습: 같은 pipeline을 반복 실행해 cache 동작 확인
- [ ] 실습: artifact URI와 object store 파일 비교
- [ ] 실습: run metadata를 기준으로 재현성 체크리스트 작성

자료: `chapters/09-pipeline-artifacts-metadata-cache/README.md`

## 10. Pipeline 운영: schedule, recurring run, API, multi-user isolation

- [ ] recurring run과 run trigger 사용 사례 이해
- [ ] KFP API, CLI, SDK 인증 흐름 학습
- [ ] namespace별 pipeline 격리와 shared pipeline 관리 방식 이해
- [ ] 실습: recurring run 생성
- [ ] 실습: SDK로 run 목록 조회와 삭제
- [ ] 실습: 다른 namespace에서 접근 가능한 범위 확인

자료: `chapters/10-pipeline-operations/README.md`

## 11. Kubeflow Trainer와 학습 job

- [ ] Kubeflow Trainer와 legacy Training Operator 차이 확인
- [ ] TrainJob, runtime, job template, lifecycle 개념 이해
- [ ] PyTorch, JAX, XGBoost 등 framework별 학습 job 구조 비교
- [ ] 실습: 단일 node PyTorch TrainJob 실행
- [ ] 실습: 학습 로그, artifact, checkpoint 저장 위치 확인
- [ ] 실습 마무리: job cleanup과 결과 기록

자료: `chapters/11-trainer-trainjob/README.md`

## 12. 분산 학습: PyTorch, XGBoost, DeepSpeed, scheduling

- [ ] worker, launcher, rendezvous, replica, GPU resource request 이해
- [ ] distributed training에서 storage와 network가 중요한 이유 정리
- [ ] Volcano, Kueue, coscheduling 같은 batch scheduling 개념 확인
- [ ] 실습: multi-worker PyTorch 또는 XGBoost 학습 job 작성
- [ ] 실습: GPU/CPU resource 변경에 따른 scheduling 결과 확인
- [ ] 실습: failure와 retry 동작 관찰

자료: `chapters/12-distributed-training/README.md`

## 13. Katib로 hyperparameter tuning

- [ ] Katib Experiment, Trial, objective, search algorithm 개념 이해
- [ ] random, grid, Bayesian optimization, early stopping 차이 정리
- [ ] metrics collector와 trial template 동작 이해
- [ ] 실습: 간단한 모델의 hyperparameter tuning 실행
- [ ] 실습: Katib UI에서 trial 결과 비교
- [ ] 실습: best trial 결과를 pipeline 또는 registry로 연결하는 흐름 설계

자료: `chapters/13-katib-hpo/README.md`

## 14. Model Registry, Model Catalog, Kubeflow Hub

- [ ] Kubeflow Hub, Model Registry, Model Catalog의 관계 이해
- [ ] registered model, model version, artifact metadata, external model source 개념 정리
- [ ] Pipeline/Trainer 결과를 Model Registry에 등록하는 시점 학습
- [ ] 실습: Python client 또는 REST API로 model 등록
- [ ] 실습: model version과 artifact URI 확인
- [ ] 실습: 등록된 model을 KServe 배포 입력으로 연결

자료: `chapters/14-model-registry-hub/README.md`

## 15. MLflow와 Kubeflow의 차이와 연동

- [ ] MLflow Tracking, Model Registry, Model Serving의 역할 이해
- [ ] Kubeflow Pipelines/Trainer/Model Registry와 MLflow 기능 범위 비교
- [ ] MLflow는 experiment tracking에 강하고, Kubeflow는 Kubernetes-native workflow와 platform orchestration에 강하다는 관점 정리
- [ ] MinIO/S3 artifact store를 MLflow와 Kubeflow가 함께 쓰는 구조 이해
- [ ] 실습: MLflow tracking server와 MinIO 구성
- [ ] 실습: Pipeline step에서 MLflow run 기록
- [ ] 실습: MLflow model URI와 Kubeflow Model Registry artifact URI 비교

자료: `chapters/15-mlflow-comparison-integration/README.md`

## 16. KServe와 Kubeflow 모델 서빙

- [ ] KServe `InferenceService` 추상화 복습
- [ ] predictor, transformer, explainer, runtime, storage initializer 이해
- [ ] Kubeflow Dashboard/Models Web App과 KServe 관계 확인
- [ ] Model Registry에 등록된 model을 KServe로 배포하는 흐름 정리
- [ ] 실습: sklearn 또는 PyTorch model 배포
- [ ] 실습: autoscaling, scale-to-zero, canary rollout 확인
- [ ] 실습: 기존 `model-serving` KServe 챕터와 비교 정리

자료: `chapters/16-kserve-serving/README.md`

## 17. Spark Operator와 데이터 처리 workflow

- [ ] SparkApplication CRD와 driver/executor pod 구조 이해
- [ ] Kubeflow Notebook, Pipeline, Spark Operator 연동 방식 학습
- [ ] batch data preprocessing을 pipeline 앞단에 배치하는 패턴 정리
- [ ] 실습: SparkApplication 실행
- [ ] 실습: object store의 입력/출력 데이터 경로 확인
- [ ] 실습: Spark job metrics와 log 확인

자료: `chapters/17-spark-operator/README.md`

## 18. GenAI/LLM workflow와 Kubeflow

- [ ] Kubeflow에서 LLM fine-tuning, evaluation, deployment workflow를 구성하는 방식 이해
- [ ] Trainer, Katib, Pipelines, Model Registry, KServe를 LLM lifecycle에 매핑
- [ ] GPU scheduling, checkpoint, model artifact size, serving runtime 이슈 정리
- [ ] 실습: 작은 모델 fine-tuning workflow 설계
- [ ] 실습: pipeline으로 evaluation metric 기록
- [ ] 실습: registry와 serving까지 이어지는 end-to-end 흐름 작성

자료: `chapters/18-genai-llm-workflow/README.md`

## 19. 관측성, 로그, metrics, troubleshooting

- [ ] Kubeflow component별 log 확인 위치 정리
- [ ] Prometheus, Grafana, pod metrics, GPU metrics 관측 방식 이해
- [ ] Pipeline failure, Notebook pending, storage credential error, Istio routing error 원인 분류
- [ ] 실습: 주요 namespace pod 상태 점검 script 작성
- [ ] 실습: 실패한 pipeline run과 trainer job debug
- [ ] 실습: troubleshooting runbook 작성

자료: `chapters/19-observability-troubleshooting/README.md`

## 20. 보안, 인증, 권한, 멀티테넌시

- [ ] Dex/OIDC, Istio auth policy, Kubernetes RBAC 관계 이해
- [ ] Profile 기반 namespace isolation과 resource quota 설정 학습
- [ ] secret 관리, image pull secret, object store credential 관리 방식 정리
- [ ] 실습: 사용자별 접근 권한 확인
- [ ] 실습: namespace resource quota 적용
- [ ] 실습: secret 노출 위험 점검표 작성

자료: `chapters/20-security-multitenancy/README.md`

## 21. 백업, 업그레이드, 운영 체크리스트

- [ ] Kubeflow upgrade 전 확인해야 할 CRD, DB, object store, metadata backup 범위 정리
- [ ] pipeline run, artifact, model registry metadata, user namespace 복구 전략 이해
- [ ] version compatibility와 release notes 확인 습관화
- [ ] 실습: backup 대상 목록 작성
- [ ] 실습: staging cluster upgrade plan 작성
- [ ] 실습: 운영 체크리스트 템플릿 작성

자료: `chapters/21-operations-upgrade-backup/README.md`

## 22. 최종 미니 프로젝트: end-to-end ML platform

- [ ] Notebook에서 데이터 탐색과 학습 코드 작성
- [ ] Pipeline으로 preprocessing, training, evaluation 구성
- [ ] Trainer 또는 Pipeline step으로 학습 실행
- [ ] Katib로 hyperparameter tuning 선택 실습
- [ ] Model Registry에 best model 등록
- [ ] KServe로 model 배포
- [ ] MinIO/object store, metadata, log, metrics를 근거로 결과 보고서 작성
- [ ] 실습 마무리: 전체 resource cleanup과 회고 작성

자료: `chapters/22-final-project/README.md`

## 주요 공식 문서

- Kubeflow Documentation: https://www.kubeflow.org/docs/
- Kubeflow Introduction: https://www.kubeflow.org/docs/started/introduction/
- Kubeflow Architecture: https://www.kubeflow.org/docs/started/architecture/
- Installing Kubeflow: https://www.kubeflow.org/docs/started/installing-kubeflow/
- Kubeflow Notebooks: https://www.kubeflow.org/docs/components/notebooks/
- Kubeflow Pipelines: https://www.kubeflow.org/docs/components/pipelines/
- Kubeflow Trainer: https://www.kubeflow.org/docs/components/trainer/
- Kubeflow Katib: https://www.kubeflow.org/docs/components/katib/
- Kubeflow Model Registry / Hub: https://www.kubeflow.org/docs/components/model-registry/
- KServe: https://kserve.github.io/website/
- Kubeflow Spark Operator: https://www.kubeflow.org/docs/components/spark-operator/
- Kubeflow Dashboard: https://www.kubeflow.org/docs/components/central-dash/
- MLflow Model Registry: https://mlflow.org/docs/latest/ml/model-registry/
