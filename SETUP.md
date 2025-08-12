# 🚀 메모 앱 E2E 테스트 설정 및 실행 가이드

이 가이드는 메모 앱의 E2E 테스트를 설정하고 실행하는 방법을 안내합니다.

## 📋 사전 요구사항

- **Node.js 18+** 설치
- **npm** 설치
- **Supabase 프로젝트** (데이터베이스 연결용)

## 🔧 1단계: 환경 변수 설정

### 방법 1: 자동 설정 스크립트 (권장)

**Windows:**
```bash
scripts\setup-env.bat
```

**macOS/Linux:**
```bash
./scripts/setup-env.sh
```

### 방법 2: 수동 설정

1. `.env.local` 파일을 프로젝트 루트에 생성:

```bash
# Windows
copy env.example .env.local

# macOS/Linux  
cp env.example .env.local
```

2. `.env.local` 파일을 편집하여 Supabase 정보 입력:

```env
# Supabase Configuration
NEXT_PUBLIC_SUPABASE_URL=https://your-project-id.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Development Environment  
NODE_ENV=development
```

### Supabase 정보 확인 방법

1. [Supabase Dashboard](https://supabase.com/dashboard) 접속
2. 프로젝트 선택
3. **Settings** → **API** 메뉴 이동
4. **Project URL**과 **anon public** 키 복사

## 🚀 2단계: 테스트 실행

### 방법 1: 통합 스크립트 (권장)

**Windows:**
```bash
scripts\run-tests.bat
```

**macOS/Linux:**
```bash
./scripts/run-tests.sh
```

### 방법 2: 수동 실행

#### 1. 의존성 설치
```bash
npm install
npm run test:install  # Playwright 브라우저 설치
```

#### 2. 개발 서버 실행 (별도 터미널)
```bash
npm run dev
```

#### 3. 테스트 실행
```bash
# UI 모드 (권장) - 시각적으로 테스트 확인
npm run test:e2e:ui

# 헤드리스 모드 - 빠른 실행
npm run test:e2e

# 브라우저 보면서 실행
npm run test:e2e:headed

# 디버그 모드
npm run test:e2e:debug

# 특정 테스트만 실행
npx playwright test memo-creation.spec.ts --ui
```

## 📊 3단계: 테스트 결과 확인

### HTML 리포트 보기
```bash
npm run test:e2e:report
```

### 테스트 결과 파일들
- `playwright-report/` - HTML 리포트
- `test-results/` - 스크린샷, 비디오, 트레이스

## 🧪 테스트 파일 구조

```
tests/
├── memo-creation.spec.ts        # 메모 작성 상세 테스트
├── memo-creation-simple.spec.ts # 메모 작성 간단 테스트  
├── test-utils.ts               # 공통 유틸리티 함수
└── README.md                   # 테스트 상세 가이드
```

## 🎯 주요 테스트 시나리오

### 메모 작성 기능
- ✅ 새 메모 생성 전체 플로우
- ✅ 필수 필드 유효성 검사
- ✅ 마크다운 에디터 기능
- ✅ 태그 관리 (추가/제거/중복방지)
- ✅ 카테고리 선택
- ✅ 모달 UI 상호작용

## 🔍 트러블슈팅

### 자주 발생하는 문제

#### 1. 포트 3000이 이미 사용 중
```bash
# 프로세스 확인 및 종료
netstat -ano | findstr :3000  # Windows
lsof -ti:3000 | xargs kill    # macOS/Linux
```

#### 2. Playwright 브라우저 설치 오류
```bash
# 브라우저 재설치
npx playwright install --force
```

#### 3. 환경 변수 오류
- `.env.local` 파일 존재 확인
- Supabase URL/Key 정확성 확인
- 파일 권한 확인

#### 4. 테스트 타임아웃
```bash
# 타임아웃 증가하여 실행
npx playwright test --timeout=60000
```

#### 5. 개발 서버 시작 오류
```bash
# 캐시 삭제 후 재시작
npm run build
rm -rf .next  # Windows: rmdir /s .next
npm run dev
```

## 📝 추가 명령어

### 테스트 관련
```bash
# 특정 브라우저에서만 실행
npx playwright test --project=chromium

# 특정 테스트 케이스만 실행  
npx playwright test -g "새 메모 작성 성공"

# 실패한 테스트만 재실행
npx playwright test --last-failed

# 테스트 파일 감시 모드
npx playwright test --ui --watch
```

### 개발 관련
```bash
# 빌드 확인
npm run build

# 린트 실행
npm run lint

# 프로덕션 모드 실행
npm run start
```

## 🎉 완료!

모든 설정이 완료되었습니다. 이제 다음 명령어로 테스트를 실행할 수 있습니다:

**Windows:**
```bash
scripts\run-tests.bat
```

**macOS/Linux:**
```bash
./scripts/run-tests.sh
```

또는 개별 명령어:
```bash
npm run test:e2e:ui
```

---

💡 **팁**: 처음 실행 시에는 `npm run test:e2e:ui` 명령어로 UI 모드에서 테스트를 확인해보는 것을 권장합니다!