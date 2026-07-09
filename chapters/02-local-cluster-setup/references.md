# References

이 문서는 2026-07-09 기준으로 확인한 공식 문서와 근거 URL이다. Kubernetes version, kind node image, minikube driver, Kubeflow 설치 요구사항은 바뀔 수 있으므로 챕터를 수정할 때 다시 확인한다.

## Kubernetes 공식 문서

- Install and Set Up kubectl on Linux: https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/
- Declarative Management of Kubernetes Objects Using Kustomize: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/
- Namespaces: https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/
- Service Accounts: https://kubernetes.io/docs/concepts/security/service-accounts/
- Using RBAC Authorization: https://kubernetes.io/docs/reference/access-authn-authz/rbac/
- Custom Resources: https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/custom-resources/
- Operator pattern: https://kubernetes.io/docs/concepts/extend-kubernetes/operator/
- Services, Load Balancing, and Networking: https://kubernetes.io/docs/concepts/services-networking/
- Storage Classes: https://kubernetes.io/docs/concepts/storage/storage-classes/

## Local cluster 공식 문서

- kind Quick Start: https://kind.sigs.k8s.io/docs/user/quick-start/
- kind Configuration: https://kind.sigs.k8s.io/docs/user/configuration/
- minikube Start: https://minikube.sigs.k8s.io/docs/start/
- minikube Drivers: https://minikube.sigs.k8s.io/docs/drivers/

## Chapter 2에서 확인한 핵심 근거

- Kubernetes 공식 문서는 `kubectl`을 Kubernetes cluster와 통신하기 위한 command-line tool로 안내한다.
- Kubernetes 공식 Kustomize 문서는 `kubectl`에 Kustomize 기능이 포함되어 있으며 manifest를 선언적으로 관리하는 흐름을 설명한다.
- Kubernetes 공식 문서는 namespace를 하나의 cluster 안에서 resource group을 나누는 mechanism으로 설명한다.
- ServiceAccount와 RBAC는 Kubeflow controller, Notebook, Pipeline step이 Kubernetes API를 어떤 권한으로 호출하는지 이해하는 기반이다.
- Custom Resource와 Operator pattern은 Kubeflow subproject가 Kubernetes API를 확장하고 controller로 desired state를 맞추는 구조를 이해하는 기반이다.
- kind 공식 Quick Start는 Docker container node로 local Kubernetes cluster를 만드는 흐름을 제공한다.
- minikube 공식 문서는 local Kubernetes cluster를 시작하는 대안 경로와 driver 선택지를 제공한다.
