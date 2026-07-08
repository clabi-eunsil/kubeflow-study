# References

이 문서는 2026-07-08 기준으로 확인한 공식 문서와 근거 URL이다. Kubeflow subproject 이름, distribution 구성, 설치 방식, API version은 바뀔 수 있으므로 챕터를 수정할 때 다시 확인한다.

## Kubeflow 공식 문서

- Kubeflow Documentation: https://www.kubeflow.org/docs/
- Introduction: https://www.kubeflow.org/docs/started/introduction/
- Architecture: https://www.kubeflow.org/docs/started/architecture/
- Installing Kubeflow: https://www.kubeflow.org/docs/started/installing-kubeflow/
- Kubeflow Subprojects: https://www.kubeflow.org/docs/components/

## 주요 subproject 문서

- Kubeflow Dashboard: https://www.kubeflow.org/docs/components/central-dash/
- Kubeflow Notebooks: https://www.kubeflow.org/docs/components/notebooks/
- Kubeflow Pipelines: https://www.kubeflow.org/docs/components/pipelines/
- Kubeflow Trainer: https://www.kubeflow.org/docs/components/trainer/
- Kubeflow Katib: https://www.kubeflow.org/docs/components/katib/
- Kubeflow Hub / Model Registry: https://www.kubeflow.org/docs/components/model-registry/
- Kubeflow Spark Operator: https://www.kubeflow.org/docs/components/spark-operator/
- KServe Website: https://kserve.github.io/website/

## Chapter 1에서 확인한 핵심 근거

- Kubeflow 공식 Introduction 문서는 Kubeflow를 Kubernetes 위의 AI Platform 도구 기반으로 설명한다.
- 공식 Architecture 문서는 AI lifecycle 단계를 data preparation, model development, model training, model optimization, model serving으로 나누고, 각 단계에 Kubeflow subproject가 어떻게 대응되는지 설명한다.
- 공식 Architecture 문서는 Kubeflow Community Distribution의 Central Dashboard가 cluster 안 component UI를 노출하는 hub 역할을 한다고 설명한다.
- 공식 Subprojects 문서는 SDK, Spark Operator, Notebooks, Trainer, Katib, Hub, Pipelines, Dashboard, Kale를 Kubeflow logical project로 나열한다.
- KServe는 Kubeflow 공식 문서에서 ecosystem project로 분류되지만, Kubeflow 기반 모델 서빙 단계와 강하게 연결되므로 이 스터디에서는 모델 배포 단원에서 함께 다룬다.
