# Blue-Green 배포 구성 (보관용)

GCP Load Balancer, Blue/Green VM, Cloud SQL로 운영하던 시기의 배포 구성입니다. 해당 인프라는 종료되었으며 현재 배포에는 사용하지 않습니다.

| 파일 | 원래 위치 |
| --- | --- |
| `cd.yml` | `.github/workflows/cd.yml` |
| `docker-compose.prod.yml` | `docker-compose.prod.yml` |
| `Dockerfile` | `Dockerfile` |

`cd.yml`은 `.github/workflows` 밖에 있으므로 GitHub Actions에서 실행되지 않습니다. 현재 배포 방법은 [`deploy/README.md`](../../README.md)를 참고합니다.

## 정리할 외부 자원

더 이상 사용하지 않는 접근 권한은 폐기합니다.

- GitHub Secrets: `BLUE_VM_HOST`, `GREEN_VM_HOST`, `VM_USERNAME`, `VM_SSH_KEY`, `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`
- GCP: 배포용 서비스 계정, Workload Identity 연결, 이전 서비스 계정 키
- AWS: S3용 access key
- Google Cloud Console, Spotify Dashboard: 이전 도메인의 redirect URI
