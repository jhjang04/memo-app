@echo off
setlocal enabledelayedexpansion

echo 🧪 메모 앱 E2E 테스트 실행 스크립트
echo ==================================
echo.

REM .env.local 파일 확인
if not exist ".env.local" (
    echo ⚠️  .env.local 파일이 존재하지 않습니다.
    echo.
    set /p "setup_env=환경 변수를 설정하시겠습니까? (y/N): "
    if /i "!setup_env!"=="y" (
        call scripts\setup-env.bat
    ) else (
        echo ❌ .env.local 파일이 필요합니다. scripts\setup-env.bat을 실행하여 설정해주세요.
        pause
        exit /b 1
    )
)

echo ✅ .env.local 파일 확인 완료

REM Node.js 및 npm 확인
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js가 설치되어 있지 않습니다.
    pause
    exit /b 1
)

npm --version >nul 2>&1
if errorlevel 1 (
    echo ❌ npm이 설치되어 있지 않습니다.
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
for /f "tokens=*" %%i in ('npm --version') do set NPM_VERSION=%%i

echo ℹ️  Node.js 버전: !NODE_VERSION!
echo ℹ️  npm 버전: !NPM_VERSION!

REM package.json 확인
if not exist "package.json" (
    echo ❌ package.json 파일이 존재하지 않습니다.
    pause
    exit /b 1
)

REM node_modules 확인 및 설치
if not exist "node_modules" (
    echo ℹ️  의존성을 설치합니다...
    npm install
    if errorlevel 1 (
        echo ❌ 의존성 설치에 실패했습니다.
        pause
        exit /b 1
    )
    echo ✅ 의존성 설치 완료
) else (
    echo ℹ️  의존성이 이미 설치되어 있습니다.
)

REM Playwright 브라우저 설치
echo ℹ️  Playwright 브라우저를 설치합니다...
npx playwright install
if errorlevel 1 (
    echo ❌ Playwright 브라우저 설치에 실패했습니다.
    pause
    exit /b 1
)
echo ✅ Playwright 브라우저 설치 완료

echo.
echo 🎯 테스트 실행 옵션을 선택하세요:
echo 1) UI 모드로 테스트 실행 (권장)
echo 2) 헤드리스 모드로 모든 테스트 실행
echo 3) 브라우저를 보면서 테스트 실행
echo 4) 디버그 모드로 테스트 실행
echo 5) 특정 테스트 파일만 실행
echo.

set /p "choice=선택하세요 (1-5): "

if "!choice!"=="1" (
    echo ℹ️  UI 모드로 테스트를 실행합니다...
    npm run test:e2e:ui
) else if "!choice!"=="2" (
    echo ℹ️  헤드리스 모드로 모든 테스트를 실행합니다...
    npm run test:e2e
) else if "!choice!"=="3" (
    echo ℹ️  브라우저를 보면서 테스트를 실행합니다...
    npm run test:e2e:headed
) else if "!choice!"=="4" (
    echo ℹ️  디버그 모드로 테스트를 실행합니다...
    npm run test:e2e:debug
) else if "!choice!"=="5" (
    echo.
    echo 사용 가능한 테스트 파일:
    echo - memo-creation.spec.ts (상세 테스트)
    echo - memo-creation-simple.spec.ts (간단 테스트)
    echo.
    set /p "test_file=실행할 테스트 파일명을 입력하세요: "
    
    if exist "tests\!test_file!" (
        echo ℹ️  !test_file! 테스트를 실행합니다...
        npx playwright test !test_file! --ui
    ) else (
        echo ❌ 테스트 파일 'tests\!test_file!'을 찾을 수 없습니다.
        pause
        exit /b 1
    )
) else (
    echo ❌ 잘못된 선택입니다.
    pause
    exit /b 1
)

echo ✅ 테스트 실행이 완료되었습니다!

REM 테스트 리포트가 있다면 안내
if exist "playwright-report" (
    echo.
    echo ℹ️  테스트 리포트를 보려면 다음 명령어를 실행하세요:
    echo    npm run test:e2e:report
)

echo.
echo 🎉 모든 작업이 완료되었습니다!
pause