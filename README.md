# 📝 메모 앱 (Memo App)

**핸즈온 실습용 Next.js 메모 애플리케이션**

Supabase 데이터베이스 기반의 완전한 CRUD 기능을 갖춘 메모 앱으로, MCP 연동 및 GitHub PR 생성 실습의 기반이 되는 프로젝트입니다.

## 🚀 주요 기능

- ✅ 메모 생성, 읽기, 수정, 삭제 (CRUD)
- 📂 카테고리별 메모 분류 (개인, 업무, 학습, 아이디어, 기타)
- 🏷️ 태그 시스템으로 메모 태깅
- 🔍 제목, 내용, 태그 기반 실시간 검색
- 📱 반응형 디자인 (모바일, 태블릿, 데스크톱)
- 💾 Supabase PostgreSQL 데이터베이스 저장 (실시간 동기화)
- 🎨 모던한 UI/UX with Tailwind CSS

## 🛠 기술 스택

- **Framework**: Next.js 15.4.4 (App Router)
- **Language**: TypeScript
- **Styling**: Tailwind CSS v4
- **Database**: Supabase (PostgreSQL)
- **Client Library**: @supabase/supabase-js
- **State Management**: React Hooks (useState, useEffect, useMemo)
- **Package Manager**: npm

## 📦 설치 및 실행

### 1. 의존성 설치

```bash
npm install
```

### 2. Supabase 프로젝트 설정

1. [Supabase](https://supabase.com)에서 새 프로젝트 생성
2. 프로젝트 URL과 anon key 복사
3. `.env.local` 파일 생성 및 환경변수 설정:

```bash
NEXT_PUBLIC_SUPABASE_URL=your_supabase_project_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
```

### 3. 데이터베이스 스키마 설정

1. Supabase 대시보드의 SQL Editor로 이동
2. `supabase-schema.sql` 파일의 내용을 복사하여 실행
3. 테이블과 정책이 정상적으로 생성되었는지 확인

### 4. 개발 서버 실행

```bash
npm run dev
```

### 5. 브라우저 접속

```
http://localhost:3000
```

## 📁 프로젝트 구조

```
memo-app/
├── src/
│   ├── app/
│   │   ├── globals.css          # 글로벌 스타일
│   │   ├── layout.tsx           # 루트 레이아웃
│   │   └── page.tsx             # 메인 페이지
│   ├── components/
│   │   ├── MemoDetailModal.tsx  # 메모 상세 보기 모달
│   │   ├── MemoForm.tsx         # 메모 생성/편집 폼
│   │   ├── MemoItem.tsx         # 개별 메모 카드
│   │   └── MemoList.tsx         # 메모 목록 및 필터
│   ├── hooks/
│   │   ├── useMemos.ts          # 로컬스토리지 메모 관리 (기존)
│   │   └── useSupabaseMemos.ts  # Supabase 메모 관리 (신규)
│   ├── lib/
│   │   └── supabase.ts          # Supabase 클라이언트 설정
│   ├── types/
│   │   └── memo.ts              # 메모 타입 정의
│   └── utils/
│       ├── localStorage.ts      # LocalStorage 유틸리티 (기존)
│       └── seedData.ts          # 샘플 데이터 시딩
├── .env.local                   # 환경변수 (Supabase 설정)
├── supabase-schema.sql          # 데이터베이스 스키마
└── README.md                    # 프로젝트 문서
```

## 💡 주요 컴포넌트

### MemoItem

- 개별 메모를 카드 형태로 표시
- 편집/삭제 액션 버튼
- 카테고리 배지 및 태그 표시
- 날짜 포맷팅 및 텍스트 클램핑

### MemoForm

- 메모 생성/편집을 위한 모달 폼
- 제목, 내용, 카테고리, 태그 입력
- 태그 추가/제거 기능
- 폼 검증 및 에러 처리

### MemoList

- 메모 목록 그리드 표시
- 실시간 검색 및 카테고리 필터링
- 통계 정보 및 빈 상태 처리
- 반응형 그리드 레이아웃

## 📊 데이터 구조

```typescript
interface Memo {
  id: string // 고유 식별자
  title: string // 메모 제목
  content: string // 메모 내용
  category: string // 카테고리 (personal, work, study, idea, other)
  tags: string[] // 태그 배열
  createdAt: string // 생성 날짜 (ISO string)
  updatedAt: string // 수정 날짜 (ISO string)
}
```

## 🎯 실습 시나리오

이 프로젝트는 다음 3가지 실습의 기반으로 사용됩니다:

### 실습 1: Supabase MCP 마이그레이션 (45분)

- ✅ LocalStorage → Supabase 데이터베이스 전환 완료
- ✅ MCP를 통한 자동 스키마 생성 완료
- ✅ 기존 데이터 무손실 마이그레이션 완료

### 실습 2: 기능 확장 + GitHub PR (60분)

- 메모 즐겨찾기 기능 추가
- Cursor Custom Modes로 PR 생성
- 코드 리뷰 및 협업 실습

### 실습 3: Playwright MCP 테스트 (45분)

- E2E 테스트 작성
- 브라우저 자동화 및 시각적 테스트
- 성능 측정 및 리포트

자세한 실습 가이드는 강의자료를 참고하세요.

## 🎨 샘플 데이터

앱 첫 실행 시 6개의 샘플 메모가 자동으로 생성됩니다:

- 프로젝트 회의 준비 (업무)
- React 18 새로운 기능 학습 (학습)
- 새로운 앱 아이디어: 습관 트래커 (아이디어)
- 주말 여행 계획 (개인)
- 독서 목록 (개인)
- 성능 최적화 아이디어 (아이디어)

## 🔧 개발 가이드

### Supabase 메모 CRUD 작업

```typescript
// useSupabaseMemos 훅 사용 예시
const {
  memos, // 필터링된 메모 목록
  loading, // 로딩 상태
  createMemo, // 메모 생성 (Promise<Memo | null>)
  updateMemo, // 메모 수정 (Promise<boolean>)
  deleteMemo, // 메모 삭제 (Promise<boolean>)
  searchMemos, // 검색
  filterByCategory, // 카테고리 필터링
  stats, // 통계 정보
  refreshMemos, // 데이터 새로고침
} = useSupabaseMemos()

// 비동기 메모 생성 예시
const handleCreateMemo = async (formData: MemoFormData) => {
  const newMemo = await createMemo(formData)
  if (newMemo) {
    console.log('메모 생성 성공:', newMemo)
  } else {
    console.error('메모 생성 실패')
  }
}
```

### Supabase 클라이언트 직접 사용

```typescript
import { typedSupabase } from '@/lib/supabase'

// 모든 메모 가져오기
const { data: memos, error } = await typedSupabase
  .from('memos')
  .select('*')
  .order('created_at', { ascending: false })

// 특정 카테고리 메모 검색
const { data: workMemos } = await typedSupabase
  .from('memos')
  .select('*')
  .eq('category', 'work')

// 텍스트 검색 (제목 + 내용)
const { data: searchResults } = await typedSupabase
  .from('memos')
  .select('*')
  .or(`title.ilike.%${query}%,content.ilike.%${query}%`)
```

### 환경변수 설정

```bash
# .env.local
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here
```

## 📦 Supabase 마이그레이션 가이드

이 프로젝트는 LocalStorage에서 Supabase로 성공적으로 마이그레이션되었습니다. 

### 주요 변경사항

1. **새로운 훅**: `useSupabaseMemos.ts` 추가
2. **데이터베이스 클라이언트**: `src/lib/supabase.ts` 추가
3. **스키마 파일**: `supabase-schema.sql` 추가
4. **환경변수**: `.env.local` 파일 필요
5. **비동기 처리**: 모든 CRUD 작업이 Promise 기반으로 변경

### 마이그레이션 체크리스트

- [x] Supabase 클라이언트 라이브러리 설치
- [x] 환경변수 설정 파일 생성
- [x] 데이터베이스 스키마 정의
- [x] Supabase 클라이언트 설정
- [x] 새로운 훅 구현 (useSupabaseMemos)
- [x] 컴포넌트 비동기 처리 업데이트
- [x] 에러 핸들링 추가
- [x] 문서 업데이트

### 기존 기능 유지

- 모든 메모 CRUD 기능 정상 동작
- 카테고리 필터링 및 검색 기능
- 실시간 UI 업데이트
- 반응형 디자인
- 태그 시스템

## 🚀 배포

### Vercel 배포

```bash
npm run build
npx vercel --prod
```

**주의**: Vercel 배포 시 환경변수를 Vercel 대시보드에서 설정해야 합니다.

### Netlify 배포

```bash
npm run build
# dist 폴더를 Netlify에 드래그 앤 드롭
```

**주의**: Netlify 배포 시 환경변수를 Netlify 대시보드에서 설정해야 합니다.

## 📄 라이선스

MIT License - 학습 및 실습 목적으로 자유롭게 사용 가능합니다.

## 🤝 기여

이 프로젝트는 교육용으로 제작되었습니다. 개선사항이나 버그 리포트는 이슈나 PR로 제출해 주세요.

---

**Made with ❤️ for hands-on workshop**
