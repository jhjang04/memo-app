-- 메모 애플리케이션을 위한 Supabase 데이터베이스 스키마
-- 이 파일을 Supabase SQL 에디터에서 실행하세요

-- 메모 테이블 생성
CREATE TABLE IF NOT EXISTS public.memos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    category TEXT NOT NULL,
    tags TEXT[] DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 업데이트 시간 자동 갱신을 위한 함수 생성
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 트리거 생성 (메모 업데이트 시 updated_at 자동 갱신)
DROP TRIGGER IF EXISTS update_memos_updated_at ON public.memos;
CREATE TRIGGER update_memos_updated_at
    BEFORE UPDATE ON public.memos
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 성능 향상을 위한 인덱스 생성
CREATE INDEX IF NOT EXISTS idx_memos_category ON public.memos(category);
CREATE INDEX IF NOT EXISTS idx_memos_created_at ON public.memos(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_memos_updated_at ON public.memos(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_memos_tags ON public.memos USING GIN(tags);
CREATE INDEX IF NOT EXISTS idx_memos_title ON public.memos(title);

-- 전체 텍스트 검색을 위한 인덱스 (한국어 지원)
CREATE INDEX IF NOT EXISTS idx_memos_content_search ON public.memos 
USING GIN(to_tsvector('korean', content));
CREATE INDEX IF NOT EXISTS idx_memos_title_search ON public.memos 
USING GIN(to_tsvector('korean', title));

-- RLS (Row Level Security) 활성화
ALTER TABLE public.memos ENABLE ROW LEVEL SECURITY;

-- 정책 생성 (현재는 인증 없는 앱이므로 모든 사용자에게 접근 허용)
-- 실제 운영 환경에서는 사용자별 정책을 설정해야 합니다

-- 기존 정책이 있다면 삭제
DROP POLICY IF EXISTS "Enable read access for all users" ON public.memos;
DROP POLICY IF EXISTS "Enable insert access for all users" ON public.memos;
DROP POLICY IF EXISTS "Enable update access for all users" ON public.memos;
DROP POLICY IF EXISTS "Enable delete access for all users" ON public.memos;

-- 새 정책 생성
CREATE POLICY "Enable read access for all users" ON public.memos
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON public.memos
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON public.memos
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON public.memos
    FOR DELETE USING (true);

-- 샘플 데이터 삽입 (선택사항)
INSERT INTO public.memos (title, content, category, tags) VALUES
    ('환영합니다!', '# 메모 앱에 오신 것을 환영합니다!\n\n이것은 Supabase 데이터베이스를 사용하는 첫 번째 메모입니다.\n\n## 기능\n- 마크다운 지원\n- 카테고리별 분류\n- 태그 시스템\n- 실시간 검색', 'personal', ARRAY['환영', '시작']),
    ('프로젝트 아이디어', '## 새로운 프로젝트 아이디어\n\n1. **AI 기반 메모 정리 시스템**\n   - 자동 카테고리 분류\n   - 관련 메모 추천\n\n2. **협업 메모 플랫폼**\n   - 실시간 공유\n   - 댓글 시스템', 'idea', ARRAY['프로젝트', 'AI', '협업']),
    ('학습 계획', '# 이번 주 학습 목표\n\n## Frontend\n- [ ] React 18 새로운 기능 학습\n- [ ] Next.js 14 App Router 심화\n\n## Backend\n- [ ] Supabase 고급 기능\n- [ ] PostgreSQL 최적화', 'study', ARRAY['학습', 'React', 'Next.js', 'Supabase'])
ON CONFLICT (id) DO NOTHING;

-- 테이블 정보 확인 쿼리 (실행 후 결과 확인용)
SELECT 
    table_name,
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_schema = 'public' AND table_name = 'memos'
ORDER BY ordinal_position;