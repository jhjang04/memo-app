#!/bin/bash

# 메모 앱 환경 변수 설정 스크립트

echo "🚀 메모 앱 환경 설정을 시작합니다..."

# .env.local 파일이 존재하는지 확인
if [ -f ".env.local" ]; then
    echo "✅ .env.local 파일이 이미 존재합니다."
    read -p "기존 파일을 덮어쓰시겠습니까? (y/N): " overwrite
    if [[ $overwrite != "y" && $overwrite != "Y" ]]; then
        echo "❌ 설정을 취소했습니다."
        exit 0
    fi
fi

echo ""
echo "📋 Supabase 프로젝트 정보를 입력해주세요:"
echo "   (Supabase Dashboard > Settings > API에서 확인 가능)"
echo ""

# Supabase URL 입력
read -p "🔗 Supabase URL을 입력하세요: " supabase_url
if [ -z "$supabase_url" ]; then
    echo "❌ Supabase URL이 필요합니다."
    exit 1
fi

# Supabase Anon Key 입력  
read -p "🔑 Supabase Anon Key를 입력하세요: " supabase_key
if [ -z "$supabase_key" ]; then
    echo "❌ Supabase Anon Key가 필요합니다."
    exit 1
fi

# .env.local 파일 생성
cat > .env.local << EOF
# Supabase Configuration
NEXT_PUBLIC_SUPABASE_URL=$supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=$supabase_key

# Development Environment
NODE_ENV=development
EOF

echo ""
echo "✅ .env.local 파일이 성공적으로 생성되었습니다!"
echo ""
echo "📁 생성된 파일 내용:"
echo "----------------------------------------"
cat .env.local
echo "----------------------------------------"
echo ""
echo "🎉 환경 설정이 완료되었습니다!"
echo ""
echo "📋 다음 단계:"
echo "   1. npm install          # 의존성 설치"
echo "   2. npm run test:install # Playwright 브라우저 설치"
echo "   3. npm run dev          # 개발 서버 실행"
echo "   4. npm run test:e2e:ui  # E2E 테스트 실행"
echo ""