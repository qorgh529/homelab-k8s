# 🌐 Web Portal — Kubernetes + GitOps 홈랩 프로젝트

> 조직 내부 웹페이지를 통합 관리하는 포털 시스템을 **온프레미스 Kubernetes 환경**에서 직접 설계·구축·운영한 홈랩 프로젝트입니다.

[![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=flat&logo=kubernetes&logoColor=white)](https://kubernetes.io)
[![ArgoCD](https://img.shields.io/badge/ArgoCD-EF7B4D?style=flat&logo=argo&logoColor=white)](https://argoproj.github.io/cd)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=flat&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat&logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)](https://www.docker.com)
[![Let's Encrypt](https://img.shields.io/badge/Let's_Encrypt-003A70?style=flat&logo=letsencrypt&logoColor=white)](https://letsencrypt.org)

---

## 📌 프로젝트 목적

단순히 따라하는 튜토리얼이 아닌, **실제 운영 환경에서 발생하는 문제들을 직접 맞닥뜨리고 해결**하는 것을 목표로 구축했습니다.

- 실제 도메인(`cyanburu.com`) + HTTPS 적용으로 외부 인터넷에서 접근 가능한 서비스 운영
- GitOps 방식으로 코드 변경 시 자동 배포되는 CI/CD 파이프라인 구성
- Pod 이상 감지, 인증서 만료 임박 시 Discord·Gmail 자동 알림 구현
- 발생한 장애 14건을 모두 문서화하여 재현·해결 과정 기록

---

## 🏗️ 전체 아키텍처

```
사용자 (외부 인터넷)
    ├── https://cyanburu.com          → Hub 홈페이지 (포트폴리오/서비스 허브)
    ├── https://cyanburu.com/portal   → Web Portal
    ├── https://cyanburu.com/kingscup → King's Cup 게임 (개발 예정)
    ├── https://gitea.cyanburu.com    → Gitea (Self-hosted Git)
    └── https://argo.cyanburu.com     → ArgoCD (GitOps)
              ↓
    MSI 라우터 (포트포워딩 80/443)
              ↓
    Nginx Ingress Controller  ← TLS 종료, 도메인/경로별 라우팅
              ↓
    cert-manager              ← Let's Encrypt 인증서 자동 발급/갱신
              ↓
    Kubernetes 네임스페이스
      ├── hub           → 허브 홈페이지 (정적 nginx)
      ├── web-portal
      │     ├── Nginx Frontend  (SPA)
      │     ├── FastAPI Backend (REST API)
      │     └── PostgreSQL DB   (PVC 영구 저장)
      ├── gitea     → Self-hosted Git + Container Registry
      └── argocd    → GitOps 자동 배포 엔진
              ↑
    개발자 git push → Gitea → ArgoCD 자동 감지 & 배포
```

---

## 🛠️ 기술 스택

| 구분 | 기술 | 선택 이유 |
|------|------|-----------|
| **Container Orchestration** | Kubernetes (Docker Desktop 내장) | 온프레미스 환경에서 프로덕션과 동일한 구조 구현 |
| **GitOps** | Gitea + ArgoCD | Git을 단일 진실 소스로, 선언적 배포 자동화 |
| **Image Registry** | Gitea Container Registry | 외부 의존 없이 사내 레지스트리 자체 운영 |
| **Ingress** | Nginx Ingress Controller | 도메인/경로 기반 라우팅, TLS 종료 처리, subpath rewrite |
| **TLS** | cert-manager + Let's Encrypt | 인증서 발급·갱신 완전 자동화 |
| **Backend** | Python FastAPI | 비동기 REST API, JWT 인증 |
| **Database** | PostgreSQL + PVC | 컨테이너 재시작 후에도 데이터 영속 |
| **Cache** | Redis | King's Cup 게임 세션 관리 (개발 예정) |
| **Monitoring** | APScheduler (커스텀) | Pod 상태 1분 주기, 인증서 만료 24시간 주기 체크 |
| **Alerting** | Discord Webhook + Gmail | 장애 발생 시 즉시 알림 |
| **Hub Homepage** | 정적 HTML + nginx | 에디토리얼+사이버펑크 디자인, DB 기반 동적 카드 |

---

## ✨ 구현 기능

### 보안 (Security)
- JWT 기반 인증 / 세션 관리
- **비밀번호 5회 오류 시 계정 자동 잠금** → 관리자 해제
- **최초 로그인 강제 비밀번호 변경** (임시 비밀번호 발급 포함)
- **Nginx Rate Limiting** — 로그인 API 분당 5회 제한 (Brute Force 방어)
- HTTPS 자동 리다이렉트 (`ssl-redirect: "true"`)

### 모니터링 & 알림 (Observability)
- Pod 상태 1분마다 자동 체크 → 이상/복구 시 **Discord + Gmail 알림**
- 인증서 만료 24시간 주기 체크 → 만료 임박 시 Gmail 알림
- **웹 UI에서 알림 채널 관리** (Discord/Gmail/혼합 채널 다중 등록)
- DB 기반 알림 설정 → Pod 재시작 후에도 설정 유지

### 허브 홈페이지 (Hub Homepage)
- **포트폴리오 겸 서비스 허브** — `cyanburu.com/` 에서 모든 서비스로 이동
- **에디토리얼 + 사이버펑크 디자인** — 세리프 타이포그래피, 민트 네온 호버, 터미널 블록
- **DB 기반 동적 카드** — 관리자 페이지에서 카드 추가/수정/삭제 시 즉시 반영
- API 실패 시 정적 카드로 자동 폴백 처리
- `hub` 네임스페이스에 독립 배포 (nginx 정적 서빙)

### 관리자 기능
- 사용자 계정 생성/삭제, 접근 권한 설정 (체크박스 UI)
- 임시 비밀번호 자동 생성 및 발급
- 공지사항 / 관리자 요청 게시판 (댓글·답글 포함)
- 사용자 상태 태그: `정상` / `🔒잠김` / `초기PW` / `변경요청`
- **🏠 홈 카드 관리** — 허브 홈페이지 카드 추가/수정/삭제/순서 변경/공개 여부 설정

---

## 📅 구축 이력

| 날짜 | 주요 작업 |
|------|-----------|
| 2026-04-06 | K8s 초기 구축, FastAPI + Nginx + PostgreSQL 배포, Gitea + ArgoCD GitOps 구성 |
| 2026-04-10 | 도메인 연결 (HTTPS), cert-manager, CoreDNS 헤어핀 NAT 우회, 보안 기능 강화 |
| 2026-04-27 | Discord/Gmail 알림 추가, APScheduler 모니터링, 알림 채널 관리 UI |
| 2026-05-19 | 허브 홈페이지 구축, URL 구조 개편 (`/` → `/portal`), 홈 카드 관리 기능 추가 |

---

## 🔥 트러블슈팅 (14건 해결)

실제 구축 과정에서 겪은 장애와 해결 방법을 기록합니다.

<details>
<summary>1. NodePort 포트 충돌</summary>

**증상** `provided port is already allocated`
**원인** 해당 NodePort가 다른 서비스에서 이미 사용 중
**해결** `k8s/05-frontend.yaml`에서 NodePort 번호 변경 후 서비스 재적용

</details>

<details>
<summary>2. Backend CrashLoopBackOff — Liveness Probe 실패</summary>

**증상** `Liveness probe failed: HTTP probe failed with statuscode: 404`
**원인** DB 연결 대기 중 liveness probe가 먼저 실패해 K8s가 강제 재시작
**해결** `initialDelaySeconds: 60`, `failureThreshold: 5`로 대기 시간 증가

</details>

<details>
<summary>3. Nginx API 프록시 실패 — JSON 파싱 오류</summary>

**증상** 로그인 시 `Unexpected token '<', "<html>..." is not valid JSON`
**원인** Nginx가 `/api/` 요청을 백엔드로 전달하지 못하고 HTML 반환
**해결** `proxy_pass`를 K8s 내부 FQDN(`backend-service.web-portal.svc.cluster.local`)으로 변경

</details>

<details>
<summary>4. ArgoCD — authentication required: Unauthorized</summary>

**증상** `failed to list refs: authentication required`
**원인** ArgoCD가 Gitea 저장소 인증 정보 없음
**해결** `argocd.argoproj.io/secret-type=repository` 레이블이 있는 Secret 직접 생성

</details>

<details>
<summary>5. RepeatedResourceWarning — 리소스 중복</summary>

**증상** `Resource appeared 2 times among application resources`
**원인** `k8s/` 폴더 내 동일 리소스를 정의하는 YAML 중복 존재
**해결** 중복 파일 삭제 후 push

</details>

<details>
<summary>6. ImagePullBackOff — Gitea Registry HTTP 접근 오류</summary>

**증상** `server gave HTTP response to HTTPS client`
**원인** Gitea Registry가 HTTP인데 Docker가 HTTPS로 접근 시도
**해결** Docker Desktop `insecure-registries` 설정 추가

</details>

<details>
<summary>7. Gitea Container Registry 로그인 실패 (context deadline exceeded)</summary>

**증상** `Get "http://...:30000/v2/": context deadline exceeded`
**원인** Gitea ROOT_URL이 `localhost`로 설정되어 token 요청이 외부로 나가지 못함
**해결** Helm upgrade로 `ROOT_URL`, `DOMAIN`, Packages 활성화 설정 변경

</details>

<details>
<summary>8. K8s 내부 Gitea Registry 이미지 Pull 실패</summary>

**증상** 외부에서는 push 성공, Pod는 `ImagePullBackOff`
**원인** K8s Pod → 외부 IP 경로 불안정
**해결** image 주소를 K8s 내부 서비스명(`gitea-http.gitea.svc.cluster.local:3000`)으로 변경

</details>

<details>
<summary>9. 로그인 실패 — 비밀번호 해시 오염</summary>

**증상** 올바른 계정으로도 로그인 실패
**원인** 터미널 색상 코드(`\x1B[0m`)가 bcrypt 해시에 섞여 DB에 저장됨
**해결** Backend Pod에서 Python으로 해시 재생성 후 DB 직접 업데이트

</details>

<details>
<summary>10. git push 거절 — non-fast-forward</summary>

**증상** `Updates were rejected because the tip of your current branch is behind`
**원인** Gitea UI에서 직접 파일 수정으로 로컬-원격 브랜치 diverge
**해결** `git pull origin main --rebase` 후 push

</details>

<details>
<summary>11. cert-manager HTTP01 Challenge Pending — 헤어핀 NAT</summary>

**증상** `propagation check failed: context deadline exceeded`
**원인** cert-manager가 K8s 내부에서 외부 도메인으로 self-check 시 헤어핀 NAT 미지원으로 타임아웃
**해결** CoreDNS에 내부 도메인을 직접 등록 → K8s 내부에서 도메인을 내부 IP로 해석

</details>

<details>
<summary>12. Ingress Controller EXTERNAL-IP가 localhost로 표시</summary>

**증상** `kubectl get svc -n ingress-nginx` → EXTERNAL-IP: `localhost`
**원인** Docker Desktop 환경의 정상 동작 (`localhost` = 실제 PC)
**해결** 포트포워딩을 NodePort가 아닌 **80/443 → PC 내부 IP:80/443**으로 직접 설정

</details>

<details>
<summary>13. git commit 실패 — Author identity unknown</summary>

**증상** `fatal: unable to auto-detect email address`
**원인** Git 사용자 정보 미설정
**해결** `git config --global user.email`, `user.name` 설정

</details>

<details>
<summary>14. Gitea Registry ImagePullBackOff — 토큰 인증 헤어핀 NAT</summary>

**증상** `Get "http://gitea-http...svc.cluster.local:3000/v2/token?...": context deadline exceeded`
**원인** Docker 데몬이 K8s 내부 DNS를 해석하지 못해 토큰 인증 실패
**해결** image 주소와 Registry Secret을 외부 IP(`192.168.10.101:30000`)로 통일

</details>

<details>
<summary>15. hub namespace not found — Registry Secret 생성 실패</summary>

**증상** `error: failed to create secret namespaces "hub" not found`
**원인** 네임스페이스 생성 전에 Secret 생성 명령어를 먼저 실행
**해결** `kubectl create namespace hub` 먼저 실행 후 Secret 생성

</details>

<details>
<summary>16. Ingress host+path 충돌 (BadRequest)</summary>

**증상** `admission webhook "validate.nginx.ingress.kubernetes.io" denied the request: host "cyanburu.com" and path "/" is already defined`
**원인** 기존 `web-portal-ingress`가 `cyanburu.com /` 경로를 점유 중인 상태에서 `hub-ingress` 생성 시도
**해결** `08-ingress.yaml`을 `/portal` 경로로 먼저 apply 하여 `/` 경로를 비운 뒤 `hub-ingress` apply

</details>

<details>
<summary>17. 홈 카드 관리 탭 내용 미표시 — div 위치 오류</summary>

**증상** 관리자 탭 클릭 시 `Cannot read properties of null (reading 'classList')` 오류, 탭 내용 빈 화면
**원인** `page-admin-hub-cards` div가 `</main>` 태그 밖에 위치하여 JS가 null 반환
**해결** `sed` 명령으로 해당 div를 `</main>` 안으로 이동 후 재빌드

</details>

<details>
<summary>18. hub 홈페이지 카드 미반영 — 구버전 이미지 배포</summary>

**증상** 관리자 페이지에서 카드 추가/수정해도 `cyanburu.com` 메인 페이지에 반영 안 됨
**원인** `hub/index.html`에 동적 카드 로딩 코드가 없는 구버전 정적 파일이 배포됨
**해결** `/portal/api/homepage/cards` 호출하는 동적 로딩 버전으로 `hub/index.html` 교체 후 재빌드

</details>

---

## 📁 프로젝트 구조

```
nginx-portal/
├── backend/
│   ├── main.py          # FastAPI 전체 API 로직 (인증, 사용자 관리, 게시판, 홈 카드 관리)
│   ├── notifier.py      # Discord/Gmail 알림 모듈 (DB 기반 다중 채널)
│   ├── monitor.py       # APScheduler 모니터링 (Pod 상태, 인증서 만료)
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/
│   ├── index.html       # 싱글 페이지 앱 (SPA) — 🏠 홈 카드 관리 탭 포함
│   ├── nginx.conf       # Nginx 설정 + Rate Limiting + /api/* 프록시 (/portal subpath 대응)
│   └── Dockerfile
├── hub/                 # 허브 홈페이지 (cyanburu.com/)
│   ├── index.html       # 포트폴리오/서비스 허브 — 동적 카드 로딩
│   └── Dockerfile
├── k8s/
│   ├── 00-hub.yaml           # hub 네임스페이스 + Deployment + Service
│   ├── 01-namespace.yaml
│   ├── 02-postgres.yaml      # PostgreSQL + PVC
│   ├── 03-secrets.yaml.example # DB / JWT 시크릿 템플릿 (실제 파일은 .gitignore)
│   ├── 04-backend.yaml       # FastAPI Deployment
│   ├── 05-frontend.yaml      # Nginx Deployment
│   ├── 07-clusterissuer.yaml # Let's Encrypt ClusterIssuer
│   ├── 08-ingress.yaml       # cyanburu.com/portal
│   ├── 09-ingress-gitea.yaml
│   ├── 10-ingress-argocd.yaml
│   └── 13-ingress-hub.yaml   # cyanburu.com/ → hub
├── 06-argocd-app.yaml   # ArgoCD Application (k8s/ 폴더 밖 — 순환 참조 방지)
└── README.md
```

---

## 🚀 배포 방법

### 사전 요구 사항
- Docker Desktop (Kubernetes 활성화)
- kubectl, helm 설치
- 공인 도메인 (A 레코드 → 공인 IP 연결)
- 라우터 포트포워딩 설정 (80, 443)

### 핵심 배포 순서

```bash
# 1. Nginx Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.10.0/deploy/static/provider/cloud/deploy.yaml

# 2. cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.14.4/cert-manager.yaml

# 3. CoreDNS 헤어핀 NAT 우회 설정
kubectl patch configmap coredns -n kube-system --patch-file coredns-patch.yaml
kubectl rollout restart deployment/coredns -n kube-system

# 4. 이미지 빌드 & Push
docker build -t <registry>/portal-backend:latest ./backend/
docker build -t <registry>/portal-frontend:latest ./frontend/
docker push <registry>/portal-backend:latest
docker push <registry>/portal-frontend:latest

# 5. K8s 리소스 배포
kubectl apply -f k8s/

# 6. ArgoCD Application 등록
kubectl apply -f 06-argocd-app.yaml
```

자세한 배포 가이드는 [배포 문서](docs/deployment.md)를 참고하세요.

---

## 📊 배운 점 / 핵심 인사이트

| 문제 유형 | 배운 점 |
|-----------|---------|
| **헤어핀 NAT** | K8s 내부에서 외부 도메인으로 self-check 시 발생하는 네트워크 루프 → CoreDNS 내부 오버라이드로 해결 |
| **Docker 데몬 vs kubelet DNS** | kubelet은 K8s 내부 DNS 사용 가능, Docker 데몬은 호스트 DNS만 사용 → 레지스트리 주소 통일 필요 |
| **GitOps 순환 참조** | ArgoCD Application YAML을 감시 대상 폴더 안에 넣으면 무한 루프 → 폴더 밖 별도 관리 |
| **컨테이너 시작 순서** | DB 준비 전 백엔드 probe 실행 → `initialDelaySeconds`로 의존성 순서 제어 |
| **bcrypt 해시 오염** | 터미널 ANSI 색상 코드가 해시에 섞이는 엣지 케이스 → 출력값 직접 검증 필요 |
| **Ingress 경로 충돌** | 같은 host+path가 다른 네임스페이스에 이미 등록된 경우 새 Ingress 생성 불가 → 기존 Ingress 먼저 수정 후 신규 적용 |
| **subpath Ingress 설계** | 단일 도메인에서 경로별로 다른 네임스페이스를 라우팅할 때 `rewrite-target`으로 prefix strip 처리 필요 |
| **정적 파일 vs 동적 API** | 허브 홈페이지를 정적 파일로 서빙하면서 다른 네임스페이스 API를 호출하는 구조 → 같은 도메인이므로 CORS 없이 fetch 가능 |

---

## 🔜 개선 예정 (Next Steps)

- [ ] **King's Cup 게임 개발** — FastAPI WebSocket + React + Redis, `cyanburu.com/kingscup`
- [ ] GitHub Actions CI/CD 파이프라인 구성 (자동 빌드 → Push → ArgoCD sync)
- [ ] Helm Chart로 패키징 (values.yaml 환경별 분리)
- [ ] Prometheus + Grafana 모니터링 스택 도입
- [ ] Terraform으로 Azure 인프라 IaC 관리
- [ ] Trivy 이미지 취약점 스캔 → GitHub Actions 통합

---

## 📄 라이선스

MIT License
