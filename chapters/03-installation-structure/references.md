# References

이 문서는 2026-07-09 기준으로 확인한 공식 문서와 근거 URL이다. Kubeflow Community Distribution release, Kubernetes 지원 version, dependency manifest, image tag, packaged distribution 정책은 바뀔 수 있으므로 챕터를 수정할 때 다시 확인한다.

## Kubeflow 공식 문서

- Installing Kubeflow: https://www.kubeflow.org/docs/started/installing-kubeflow/
- Kubeflow Subprojects: https://www.kubeflow.org/docs/components/
- Kubeflow Architecture: https://www.kubeflow.org/docs/started/architecture/
- Kubeflow Community Distribution releases: https://www.kubeflow.org/docs/releases/
- Get Support: https://www.kubeflow.org/docs/started/support/

## Kubeflow Community Distribution

- GitHub repository: https://github.com/kubeflow/community-distribution
- Latest stable release branch mentioned by official docs on 2026-07-09: https://github.com/kubeflow/community-distribution/tree/v26.03.1
- Master branch install instructions: https://github.com/kubeflow/community-distribution

## Kubernetes 공식 문서

- Declarative Management of Kubernetes Objects Using Kustomize: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/
- Custom Resources: https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/custom-resources/
- Operator pattern: https://kubernetes.io/docs/concepts/extend-kubernetes/operator/
- Namespaces: https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/
- Service Accounts: https://kubernetes.io/docs/concepts/security/service-accounts/
- Using RBAC Authorization: https://kubernetes.io/docs/reference/access-authn-authz/rbac/

## Chapter 3에서 확인한 핵심 근거

- Kubeflow 공식 Installing 문서는 설치 방식을 standalone subproject와 Kubeflow Distribution으로 나누어 설명한다.
- Kubeflow 공식 Installing 문서는 Community Distribution의 stable/conservative path로 latest stable release 사용을 권장하며, 2026-07-09 기준 문서에는 `v26.03.1` branch가 안내되어 있다.
- Kubeflow 공식 Installing 문서는 packaged distribution이 각 maintainer가 개발하고 지원하는 배포판이며, Kubeflow community가 특정 distribution을 보증하거나 인증하지 않는다고 설명한다.
- Kubeflow 공식 Subprojects 문서는 Hub, Katib, Notebooks, Pipelines, Spark Operator, Trainer 등을 graduated project로 나열한다.
- Kubernetes Kustomize 문서는 manifest를 선언적으로 조합하고 `kubectl kustomize` 또는 `kubectl apply -k`로 다루는 흐름을 설명한다.
- Kubernetes Custom Resources와 Operator pattern 문서는 Kubeflow가 CRD와 controller로 Kubernetes API를 확장하는 구조를 이해하는 기반이다.
