# 메모 앱 E2E 테스트

이 디렉토리에는 메모 앱의 End-to-End 테스트가 포함되어 있습니다.

## 📁 파일 구조

```
tests/
├── README.md                    # 테스트 가이드 (이 파일)
├── test-utils.ts               # 공통 테스트 유틸리티 함수
├── memo-creation.spec.ts       # 메모 작성 기능 상세 테스트
└── memo-creation-simple.spec.ts # 메모 작성 기능 간단 테스트
```

## 🧪 테스트 파일 설명

### `memo-creation.spec.ts`
"새 메모 작성" 기능에 대한 포괄적인 테스트 스위트:

- ✅ **전체 플로우 테스트**: 메모 생성부터 저장까지 전 과정
- ✅ **필수 필드 유효성 검사**: 제목/내용 누락 시 검증
- ✅ **모달 닫기 기능**: X버튼, 취소, ESC 키 등 다양한 방법
- ✅ **마크다운 에디터**: 실시간 미리보기 및 렌더링 확인
- ✅ **태그 관리**: 추가, 제거, 중복 방지 기능
- ✅ **카테고리 선택**: 모든 카테고리 옵션 검증

### `memo-creation-simple.spec.ts`
핵심 기능만 빠르게 검증하는 간단한 테스트:

- ✅ **기본 메모 작성 성공 케이스**
- ✅ **필수 필드 검증**

### `test-utils.ts`
테스트에서 재사용되는 공통 유틸리티 함수들:

- 🔧 **navigateToMemoApp()**: 앱 페이지 이동 및 로딩 대기
- 🔧 **openNewMemoModal()**: 새 메모 작성 모달 열기
- 🔧 **fillMemoForm()**: 메모 폼 데이터 입력
- 🔧 **saveMemo()**: 메모 저장 및 완료 확인
- 🔧 **getMemoCount()**: 현재 메모 개수 조회
- 🔧 **TestData**: 테스트용 샘플 데이터 제공

## 🚀 테스트 실행 방법

### 1. 의존성 설치
```bash
npm install
npm run test:install  # Playwright 브라우저 설치
```

### 2. 개발 서버 실행
```bash
npm run dev  # http://localhost:3000에서 실행
```

### 3. 테스트 실행
```bash
# 모든 테스트 실행 (헤드리스 모드)
npm run test:e2e

# UI 모드로 테스트 실행 (권장)
npm run test:e2e:ui

# 브라우저를 보면서 테스트 실행
npm run test:e2e:headed

# 디버그 모드로 테스트 실행
npm run test:e2e:debug

# 특정 테스트 파일만 실행
npx playwright test memo-creation.spec.ts

# 특정 테스트 케이스만 실행
npx playwright test -g "새 메모 작성 성공"
```

### 4. 테스트 결과 확인
```bash
# HTML 리포트 보기
npm run test:e2e:report
```

## 🎯 테스트 시나리오

### 메모 작성 기능 테스트 시나리오

1. **성공 시나리오**
   - 새 메모 버튼 클릭
   - 제목, 내용, 카테고리, 태그 입력
   - 저장 버튼 클릭
   - 메모 목록에 새 메모 표시 확인
   - 메모 개수 증가 확인

2. **유효성 검사 시나리오**
   - 제목 누락 시 경고 메시지
   - 내용 누락 시 경고 메시지
   - 모달이 닫히지 않고 유지됨

3. **UI 상호작용 시나리오**
   - 모달 열기/닫기 (X버튼, 취소, ESC)
   - 마크다운 실시간 미리보기
   - 태그 추가/제거
   - 카테고리 선택

## 🔧 테스트 설정

### `playwright.config.ts` 주요 설정

```typescript
{
  baseURL: 'http://localhost:3000',
  webServer: {
    command: 'npm run dev',
    url: 'http://localhost:3000',
    reuseExistingServer: !process.env.CI,
  },
  use: {
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
    trace: 'on-first-retry',
  },
  projects: [
    'chromium', 'firefox', 'webkit',
    'Mobile Chrome', 'Mobile Safari'
  ]
}
```

## 📊 테스트 커버리지

현재 구현된 테스트 커버리지:

| 기능 영역 | 테스트 상태 | 설명 |
|-----------|-------------|------|
| 메모 생성 | ✅ 완료 | 전체 플로우, 유효성 검사, UI 상호작용 |
| 메모 조회 | 🔄 예정 | 목록 보기, 상세 보기, 검색 |
| 메모 수정 | 🔄 예정 | 편집 모달, 데이터 로드, 저장 |
| 메모 삭제 | 🔄 예정 | 삭제 확인, 목록에서 제거 |
| 검색/필터 | 🔄 예정 | 실시간 검색, 카테고리 필터 |

## 🐛 트러블슈팅

### 자주 발생하는 문제들

1. **테스트 시간 초과**
   ```bash
   # 타임아웃 증가
   npx playwright test --timeout=60000
   ```

2. **개발 서버가 실행되지 않음**
   ```bash
   # 수동으로 개발 서버 실행 후 테스트
   npm run dev
   npx playwright test --headed
   ```

3. **브라우저 설치 문제**
   ```bash
   # 브라우저 재설치
   npx playwright install --force
   ```

## 📝 테스트 작성 가이드라인

1. **테스트 이름은 한글로 명확하게**
   ```typescript
   test('새 메모 작성 - 전체 플로우 테스트', async ({ page }) => {
   ```

2. **Given-When-Then 패턴 사용**
   ```typescript
   // Given: 초기 상태 설정
   const initialCount = await getMemoCount(page);
   
   // When: 사용자 액션
   await openNewMemoModal(page);
   
   // Then: 결과 검증
   await expect(page.getByText('새 메모 작성')).toBeVisible();
   ```

3. **재사용 가능한 유틸리티 함수 활용**
   ```typescript
   import { navigateToMemoApp, openNewMemoModal } from './test-utils';
   ```

4. **의미있는 테스트 데이터 사용**
   ```typescript
   await fillMemoForm(page, TestData.memo.detailed);
   ```

## 🚀 CI/CD 통합

GitHub Actions에서 테스트 실행:

```yaml
- name: Install dependencies
  run: npm ci

- name: Install Playwright
  run: npx playwright install --with-deps

- name: Run Playwright tests
  run: npm run test:e2e

- name: Upload test results
  uses: actions/upload-artifact@v3
  if: always()
  with:
    name: playwright-report
    path: playwright-report/
```