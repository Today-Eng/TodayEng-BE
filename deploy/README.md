# 단일 VM 배포

Compute Engine VM 한 대에서 Nginx(호스트), Spring Boot와 MySQL(Docker Compose)을 실행합니다. 배포는 VM에서 수동으로 진행하며, 재배포 중에는 짧은 중단이 발생합니다.

```text
Client ──HTTPS──> Nginx(80/443, 호스트) ──> 127.0.0.1:8080 app ──> mysql:3306 (Docker 내부 네트워크)
                                                     └──> GCS, TTS/STT, Gemini, Google Calendar, Spotify
```

## 1. GCP 리소스

아래 명령은 Cloud Shell에서 실행합니다. VM에서 이미지를 빌드하므로 메모리 4GB 이상을 권장합니다.

```bash
export PROJECT_ID=<프로젝트 ID> REGION=asia-northeast3 ZONE=asia-northeast3-a BUCKET=<전역에서 유일한 버킷 이름>
gcloud config set project "$PROJECT_ID"
gcloud services enable compute.googleapis.com storage.googleapis.com \
  texttospeech.googleapis.com speech.googleapis.com calendar-json.googleapis.com

# 고정 IP, VM, 방화벽(80/443)
gcloud compute addresses create todayeng-ip --region="$REGION"
gcloud compute instances create todayeng-server --zone="$ZONE" \
  --machine-type=e2-medium --boot-disk-size=30GB \
  --image-family=ubuntu-2404-lts-amd64 --image-project=ubuntu-os-cloud \
  --address=todayeng-ip --tags=todayeng-web --no-service-account --no-scopes
gcloud compute firewall-rules create todayeng-allow-web \
  --allow=tcp:80,tcp:443 --target-tags=todayeng-web
gcloud compute addresses describe todayeng-ip --region="$REGION" --format='value(address)'

# 비공개 버킷과 애플리케이션용 서비스 계정
gcloud storage buckets create "gs://$BUCKET" --location="$REGION" \
  --uniform-bucket-level-access --public-access-prevention
gcloud iam service-accounts create todayeng-app
export SA="todayeng-app@$PROJECT_ID.iam.gserviceaccount.com"
gcloud storage buckets add-iam-policy-binding "gs://$BUCKET" \
  --member="serviceAccount:$SA" --role=roles/storage.objectUser
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA" --role=roles/speech.client
gcloud iam service-accounts keys create google-credentials.json --iam-account="$SA"
```

3306과 8080 포트는 방화벽에서 열지 않습니다. 기본 SSH 규칙은 모든 IP에 열려 있으므로 IAP 대역으로 제한합니다. 이 규칙은 같은 네트워크의 다른 VM에도 적용됩니다.

```bash
gcloud compute firewall-rules update default-allow-ssh --source-ranges=35.235.240.0/20
gcloud compute ssh todayeng-server --zone="$ZONE" --tunnel-through-iap
```

로그인한 사용자는 Gemini, TTS, STT 호출 비용을 발생시킬 수 있습니다. 서비스를 공개하기 전에 API별 할당량 상한과 결제 예산 알림을 설정합니다. 예산 알림만으로는 호출이 차단되지 않습니다.

## 2. VM 초기 설정

[Docker 공식 문서](https://docs.docker.com/engine/install/ubuntu/)에 따라 Docker Engine과 Compose 플러그인을 설치한 뒤 진행합니다.

```bash
sudo apt-get update && sudo apt-get install -y nginx certbot python3-certbot-nginx git
sudo timedatectl set-timezone Asia/Seoul && sudo systemctl restart cron
sudo usermod -aG docker "$USER"   # 다시 로그인해야 적용됩니다.

# 빌드 중 메모리 부족을 막기 위한 swap
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

sudo mkdir -p /opt/todayeng && sudo chown "$USER" /opt/todayeng
git clone -b main https://github.com/Today-Eng/TodayEng-BE.git /opt/todayeng
cd /opt/todayeng
```

## 3. 환경 변수와 인증 파일

```bash
cp .env.prod.example .env && chmod 600 .env   # 값 입력
install -d -m 700 secrets                     # google-credentials.json 업로드
chmod 644 secrets/google-credentials.json
```

디렉터리는 소유자만 접근할 수 있게 두고, 파일은 컨테이너의 비 root 사용자가 읽을 수 있도록 `644`로 설정합니다. 업로드를 마치면 Cloud Shell과 로컬에 남은 키 파일은 삭제합니다.

## 4. 실행

```bash
docker compose -f docker-compose.prod.yml up -d --build --wait
curl --fail http://127.0.0.1:8080/health
```

빈 DB에서 시작하면 Flyway가 `V1__baseline.sql`부터 실행하고, 애플리케이션이 약관과 관심사 데이터를 추가합니다. `FLYWAY_BASELINE_ON_MIGRATE`는 설정하지 않습니다.

최초 실행 후 기본 질문을 등록합니다. 기본 질문이 없으면 답변 교정 중 Gemini 호출이 실패했을 때 해당 날짜의 일기를 완료하거나 삭제할 수 없게 됩니다. 관심사 데이터를 참조하므로 애플리케이션이 한 번 기동한 뒤에 실행하며, 여러 번 실행해도 중복 등록되지 않습니다. `ERROR 1242`가 발생하면 관심사 등록이 끝나지 않은 상태이므로 잠시 후 다시 실행합니다.

```bash
docker compose -f docker-compose.prod.yml exec -T mysql \
  sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql --default-character-set=utf8mb4 -u"$MYSQL_USER" "$MYSQL_DATABASE"' \
  < database/seed/default_question.sql
```

## 5. 도메인과 HTTPS

도메인의 A 레코드를 고정 IP로 설정하고 전파된 뒤 진행합니다.

```bash
export DOMAIN=<API 도메인>
sudo cp deploy/nginx/todayeng.conf /etc/nginx/sites-available/todayeng
sudo sed -i "s/api.example.com/$DOMAIN/" /etc/nginx/sites-available/todayeng
sudo ln -s /etc/nginx/sites-available/todayeng /etc/nginx/sites-enabled/todayeng
sudo nginx -t && sudo systemctl reload nginx
sudo certbot --nginx -d "$DOMAIN" --redirect
sudo certbot renew --dry-run
curl --fail "https://$DOMAIN/health"
```

`certbot`은 `/etc/nginx/sites-available/todayeng`을 직접 수정합니다. 저장소의 설정을 다시 복사하면 HTTPS 설정이 사라지므로, 이후에는 VM의 파일을 직접 수정하거나 복사한 뒤 `certbot --nginx`를 다시 실행합니다.

도메인이 정해지면 다음 값도 함께 변경합니다.

- `.env`: `GOOGLE_CALENDAR_REDIRECT_URI`, `SPOTIFY_REDIRECT_URI`, `SWAGGER_SERVER_URL`, `CORS_ALLOWED_ORIGINS`
- Google Cloud Console과 Spotify Dashboard: 동일한 redirect URI. Google 로그인용 클라이언트에는 프론트엔드 origin
- 프론트엔드: API base URL

`.env`를 변경한 뒤에는 `docker compose -f docker-compose.prod.yml up -d --wait`로 컨테이너를 다시 생성합니다. `restart`로는 변경한 값이 반영되지 않습니다.

## 재배포와 롤백

```bash
cd /opt/todayeng
git switch main && git pull --ff-only \
  && docker compose -f docker-compose.prod.yml up -d --build --wait \
  && docker image prune -f
```

진행 중인 음성 변환과 교정 작업은 재기동 후 이어지지 않으므로 사용자가 회고를 작성하지 않는 시간에 배포합니다.

롤백은 `git switch --detach <이전 커밋>` 후 같은 `up` 명령을 실행합니다. 단일 VM 구성이 포함된 커밋까지만 되돌릴 수 있습니다. DB 스키마는 되돌아가지 않으므로 새 Flyway migration이 포함된 배포 전에는 백업합니다.

`docker compose down -v`는 DB 볼륨을 삭제하므로 사용하지 않습니다.

## 백업과 복구

`deploy/backup-mysql.sh`는 `/opt/todayeng/backups`에 압축 덤프를 만들고 7일이 지난 파일을 삭제합니다. `crontab -e`에 등록합니다.

```cron
0 4 * * * /opt/todayeng/deploy/backup-mysql.sh >> /opt/todayeng/backups/backup.log 2>&1
```

`backups` 디렉터리가 없으면 로그를 쓸 수 없으므로 등록 전에 스크립트를 한 번 직접 실행합니다. 백업이 같은 디스크에 있어 VM 디스크 장애에는 대비하지 못하므로, 필요하면 별도 위치로 복사합니다.

```bash
BACKUP=backups/<파일>.sql.gz
gzip -t "$BACKUP" \
  && docker compose -f docker-compose.prod.yml stop app \
  && grep -q '^JWT_SECRET=' .env \
  && sed -i "s|^JWT_SECRET=.*|JWT_SECRET=$(openssl rand -base64 48)|" .env \
  && docker compose -f docker-compose.prod.yml exec -T mysql sh -c \
    'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql -u"$MYSQL_USER" -e "DROP DATABASE $MYSQL_DATABASE; CREATE DATABASE $MYSQL_DATABASE"' \
  && gunzip -c "$BACKUP" | docker compose -f docker-compose.prod.yml exec -T mysql \
    sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql -u"$MYSQL_USER" "$MYSQL_DATABASE"' \
  && docker compose -f docker-compose.prod.yml up -d --wait
```

각 단계는 앞 단계가 성공해야 실행됩니다. 백업 이후에 추가된 테이블이 남으면 Flyway가 실패하므로 DB를 다시 만든 뒤 복구합니다.

복구하면 백업 이후 가입한 회원의 ID가 새 회원에게 다시 부여될 수 있습니다. 이전 토큰이 다른 회원으로 인증되지 않도록 `JWT_SECRET`을 함께 교체하며, 모든 사용자는 다시 로그인해야 합니다.

## 검증

DB를 조회할 때는 다음 명령으로 접속합니다.

```bash
docker compose -f docker-compose.prod.yml exec mysql \
  sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql --default-character-set=utf8mb4 -u"$MYSQL_USER" "$MYSQL_DATABASE"'
```

| 항목 | 확인 방법 |
| --- | --- |
| Flyway | `select version, type, success from flyway_schema_history` 결과가 `1, SQL, 1` |
| 기본 질문 | `select question_type, count(*) from default_question group by question_type` 결과가 `MAIN` 78건, `FOLLOW_UP` 8건 |
| DB 영속화 | 로그인 후 `docker compose -f docker-compose.prod.yml up -d --force-recreate --wait`, 같은 계정의 데이터 유지 |
| 포트 노출 | 외부에서 `nc -vz <고정 IP> 3306`, `8080` 접속 실패 |
| 자동 복구 | VM 재부팅 후 `docker compose ps`에서 두 서비스가 `healthy`이고 로그인 성공 (`/health`는 DB 상태를 확인하지 않음) |
| CORS | 배포된 프론트엔드에서 로그인 성공 |
| Gemini | 질문 생성과 답변 교정 후 `logs app`에 `LLM call failed` 없음 |
| GCS, TTS/STT | 테스트 계정으로 질문 음성 재생과 음성 답변 전송 |
| SSE | 도메인으로 연결했을 때 교정 결과가 바로 도착하고 2분 넘게 연결 유지 |
| OAuth | Google Calendar, Spotify 연동 후 실제 일정과 재생 곡이 회고 컨텍스트에 표시 |
| 스케줄러 | 첫 실행(03:00 또는 22:00) 이후 `select name, locked_at from shedlock`에 기록. 그전에는 비어 있는 상태가 정상이며 시각은 UTC |
| 백업 | 스크립트 직접 실행 후 `gzip -t` 통과, 다음 날 `backups/backup.log` 확인 |
