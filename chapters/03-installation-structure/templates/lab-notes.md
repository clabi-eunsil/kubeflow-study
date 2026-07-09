# Chapter 3 Lab Notes

## 기본 정보

- 날짜:
- 작성자:
- 조사한 distribution: Kubeflow Community Distribution
- release/ref: v26.03.1
- 공식 문서 확인일: 2026-07-09

## Cluster 상태

- Kubernetes distribution: kind / minikube / EKS / GKE / AKS / other
- Kubernetes version:
- current context:
- node 수:
- node 상태:
- allocatable CPU/memory:
- GPU resource:
- default StorageClass:

## Manifest 조사 결과

- manifest 다운로드 결과:
- repository path:
- 주요 `kustomization.yaml` 후보:
- namespace manifest 후보:
- CRD manifest 후보:
- dependency 후보:
  - cert-manager:
  - Istio/Gateway:
  - Dex/OIDC:
  - oauth2-proxy:
  - object store:
  - metadata DB:
- Kubeflow component 후보:
  - Dashboard:
  - Profiles:
  - Notebooks:
  - Pipelines:
  - Katib:
  - Trainer:
  - Model Registry/Hub:
  - Spark Operator:

## 설치 전 판단

- local cluster에서 설치 가능해 보이는가:
- resource blocker:
- network/image pull blocker:
- authentication/ingress blocker:
- storage/object store blocker:
- 실제 설치를 진행할 환경:
- 다음 단계:

## 명령어와 결과

```bash
kubectl config current-context
kubectl get nodes -o wide
bash scripts/01_check_cluster_readiness.sh
bash scripts/02_fetch_community_distribution.sh
bash scripts/03_inspect_manifests.sh
```

결과 요약:

```text
여기에 주요 출력과 관찰 내용을 적는다.
```
