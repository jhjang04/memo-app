@echo off
setlocal enabledelayedexpansion

echo 🚀 메모 앱 환경 설정을 시작합니다...
echo.

REM .env.local 파일이 존재하는지 확인
if exist ".env.local" (
    echo ✅ .env.local 파일이 이미 존재합니다.
    set /p "overwrite=기존 파일을 덮어쓰시겠습니까? (y/N): "
    if /i not "!overwrite!"=="y" (
        echo ❌ 설정을 취소했습니다.
        pause
        exit /b 0
    )
)

echo.
echo 📋 Supabase 프로젝트 정보를 입력해주세요:
echo    (Supabase Dashboard ^> Settings ^> API에서 확인 가능)
echo.

REM Supabase URL 입력
set /p "supabase_url=🔗 Supabase URL을 입력하세요: "
if "!supabase_url!"=="" (
    echo ❌ Supabase URL이 필요합니다.
    pause
    exit /b 1
)

REM Supabase Anon Key 입력
set /p "supabase_key=🔑 Supabase Anon Key를 입력하세요: "
if "!supabase_key!"=="" (
    echo ❌ Supabase Anon Key가 필요합니다.
    pause
    exit /b 1
)

REM .env.local 파일 생성
(
echo # Supabase Configuration
echo NEXT_PUBLIC_SUPABASE_URL=!supabase_url!
echo NEXT_PUBLIC_SUPABASE_ANON_KEY=!supabase_key!
echo.
echo # Development Environment
echo NODE_ENV=development
) > .env.local

echo.
echo ✅ .env.local 파일이 성공적으로 생성되었습니다!
echo.
echo 📁 생성된 파일 내용:
echo ----------------------------------------
type .env.local
echo ----------------------------------------
echo.
echo 🎉 환경 설정이 완료되었습니다!
echo.
echo 📋 다음 단계:
echo    1. npm install          # 의존성 설치
echo    2. npm run test:install # Playwright 브라우저 설치
echo    3. npm run dev          # 개발 서버 실행
echo    4. npm run test:e2e:ui  # E2E 테스트 실행
echo.
pause