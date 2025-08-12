#!/bin/bash

# 메모 앱 E2E 테스트 실행 스크립트

echo "🧪 메모 앱 E2E 테스트 실행 스크립트"
echo "=================================="

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 함수: 에러 메시지 출력
error() {
    echo -e "${RED}❌ 오류: $1${NC}"
    exit 1
}

# 함수: 성공 메시지 출력
success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# 함수: 정보 메시지 출력
info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# 함수: 경고 메시지 출력
warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# .env.local 파일 확인
if [ ! -f ".env.local" ]; then
    warning ".env.local 파일이 존재하지 않습니다."
    echo ""
    read -p "환경 변수를 설정하시겠습니까? (y/N): " setup_env
    if [[ $setup_env == "y" || $setup_env == "Y" ]]; then
        chmod +x scripts/setup-env.sh
        ./scripts/setup-env.sh
    else
        error ".env.local 파일이 필요합니다. scripts/setup-env.sh를 실행하여 설정해주세요."
    fi
fi

success ".env.local 파일 확인 완료"

# Node.js 및 npm 확인
if ! command -v node &> /dev/null; then
    error "Node.js가 설치되어 있지 않습니다."
fi

if ! command -v npm &> /dev/null; then
    error "npm이 설치되어 있지 않습니다."
fi

info "Node.js 버전: $(node --version)"
info "npm 버전: $(npm --version)"

# package.json 확인
if [ ! -f "package.json" ]; then
    error "package.json 파일이 존재하지 않습니다."
fi

# node_modules 확인 및 설치
if [ ! -d "node_modules" ]; then
    info "의존성을 설치합니다..."
    npm install || error "의존성 설치에 실패했습니다."
    success "의존성 설치 완료"
else
    info "의존성이 이미 설치되어 있습니다."
fi

# Playwright 브라우저 확인 및 설치
info "Playwright 브라우저를 확인합니다..."
if ! npx playwright install --dry-run &> /dev/null; then
    info "Playwright 브라우저를 설치합니다..."
    npx playwright install || error "Playwright 브라우저 설치에 실패했습니다."
    success "Playwright 브라우저 설치 완료"
else
    info "Playwright 브라우저가 이미 설치되어 있습니다."
fi

# 포트 3000 사용 중인지 확인
if lsof -Pi :3000 -sTCP:LISTEN -t >/dev/null ; then
    warning "포트 3000이 이미 사용 중입니다."
    info "기존 개발 서버를 사용합니다."
else
    info "개발 서버를 백그라운드에서 시작합니다..."
    npm run dev &
    DEV_SERVER_PID=$!
    
    # 개발 서버가 시작될 때까지 대기
    info "개발 서버 시작을 기다립니다..."
    for i in {1..30}; do
        if curl -s http://localhost:3000 > /dev/null 2>&1; then
            success "개발 서버가 시작되었습니다 (http://localhost:3000)"
            break
        fi
        if [ $i -eq 30 ]; then
            error "개발 서버 시작에 실패했습니다."
        fi
        sleep 2
    done
fi

echo ""
echo "🎯 테스트 실행 옵션을 선택하세요:"
echo "1) UI 모드로 테스트 실행 (권장)"
echo "2) 헤드리스 모드로 모든 테스트 실행"
echo "3) 브라우저를 보면서 테스트 실행"
echo "4) 디버그 모드로 테스트 실행"
echo "5) 특정 테스트 파일만 실행"
echo ""

read -p "선택하세요 (1-5): " choice

case $choice in
    1)
        info "UI 모드로 테스트를 실행합니다..."
        npm run test:e2e:ui
        ;;
    2)
        info "헤드리스 모드로 모든 테스트를 실행합니다..."
        npm run test:e2e
        ;;
    3)
        info "브라우저를 보면서 테스트를 실행합니다..."
        npm run test:e2e:headed
        ;;
    4)
        info "디버그 모드로 테스트를 실행합니다..."
        npm run test:e2e:debug
        ;;
    5)
        echo ""
        echo "사용 가능한 테스트 파일:"
        echo "- memo-creation.spec.ts (상세 테스트)"
        echo "- memo-creation-simple.spec.ts (간단 테스트)"
        echo ""
        read -p "실행할 테스트 파일명을 입력하세요: " test_file
        
        if [ -f "tests/$test_file" ]; then
            info "$test_file 테스트를 실행합니다..."
            npx playwright test $test_file --ui
        else
            error "테스트 파일 'tests/$test_file'을 찾을 수 없습니다."
        fi
        ;;
    *)
        error "잘못된 선택입니다."
        ;;
esac

# 백그라운드에서 시작한 개발 서버 종료
if [ ! -z "$DEV_SERVER_PID" ]; then
    info "개발 서버를 종료합니다..."
    kill $DEV_SERVER_PID 2>/dev/null || true
fi

success "테스트 실행이 완료되었습니다!"

# 테스트 리포트가 있다면 안내
if [ -d "playwright-report" ]; then
    echo ""
    info "테스트 리포트를 보려면 다음 명령어를 실행하세요:"
    echo "   npm run test:e2e:report"
fi

echo ""
echo "🎉 모든 작업이 완료되었습니다!"