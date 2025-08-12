import { test, expect } from '@playwright/test';

test.describe('메모 작성 기능', () => {
  test.beforeEach(async ({ page }) => {
    // 메모 앱 페이지로 이동
    await page.goto('http://localhost:3000');
    
    // 페이지가 완전히 로드될 때까지 대기
    await page.waitForLoadState('networkidle');
    
    // 메모 목록이 로드될 때까지 대기
    await expect(page.locator('text=총')).toBeVisible();
  });

  test('새 메모 작성 - 전체 플로우 테스트', async ({ page }) => {
    // Given: 초기 메모 개수 확인
    const initialMemoCountText = await page.locator('text=총').textContent();
    const initialCount = parseInt(initialMemoCountText?.match(/\d+/)?.[0] || '0');

    // When: "새 메모" 버튼 클릭
    await page.getByRole('button', { name: '새 메모' }).click();

    // Then: 새 메모 작성 모달이 열림
    await expect(page.getByText('새 메모 작성')).toBeVisible();
    
    // 모달 내 필수 요소들이 존재하는지 확인
    await expect(page.getByRole('textbox', { name: '제목 *' })).toBeVisible();
    await expect(page.getByLabel('카테고리')).toBeVisible();
    await expect(page.locator('textarea')).toBeVisible(); // 마크다운 에디터
    await expect(page.getByRole('textbox', { name: '태그를 입력하고 Enter를 누르세요' })).toBeVisible();

    // When: 메모 정보 입력
    const testTitle = '🧪 Playwright 자동화 테스트 메모';
    const testContent = `# 자동화 테스트 결과

## 테스트 항목
- ✅ 메모 생성 기능
- ✅ 폼 입력 검증
- ✅ 마크다운 에디터
- ✅ 태그 기능

## 결론
모든 기능이 정상적으로 작동합니다!`;

    // 제목 입력
    await page.getByRole('textbox', { name: '제목 *' }).fill(testTitle);

    // 카테고리 선택 (학습)
    await page.getByLabel('카테고리').selectOption('study');

    // 마크다운 에디터에 내용 입력
    await page.locator('textarea').fill(testContent);

    // 태그 추가
    const tagInput = page.getByRole('textbox', { name: '태그를 입력하고 Enter를 누르세요' });
    await tagInput.fill('자동화테스트');
    await tagInput.press('Enter');
    
    // 태그가 추가되었는지 확인
    await expect(page.getByText('#자동화테스트')).toBeVisible();

    // 추가 태그 입력
    await tagInput.fill('Playwright');
    await page.getByRole('button', { name: '추가' }).click();
    
    // 두 번째 태그가 추가되었는지 확인
    await expect(page.getByText('#Playwright')).toBeVisible();

    // When: 메모 저장
    await page.getByRole('button', { name: '저장하기' }).click();

    // Then: 모달이 닫히고 메모 목록에 새 메모가 추가됨
    await expect(page.getByText('새 메모 작성')).not.toBeVisible();
    
    // 새로 생성된 메모가 목록에 표시되는지 확인
    await expect(page.getByText(testTitle)).toBeVisible();
    
    // 메모 개수가 증가했는지 확인
    const newMemoCountText = await page.locator('text=총').textContent();
    const newCount = parseInt(newMemoCountText?.match(/\d+/)?.[0] || '0');
    expect(newCount).toBe(initialCount + 1);

    // 학습 카테고리 메모 수가 증가했는지 확인
    await expect(page.getByText('학습').first()).toBeVisible();
    
    // 생성된 메모의 상세 정보 확인
    await page.getByText(testTitle).click();
    
    // 상세 모달에서 내용 확인
    await expect(page.getByText('자동화 테스트 결과')).toBeVisible();
    await expect(page.getByText('#자동화테스트')).toBeVisible();
    await expect(page.getByText('#Playwright')).toBeVisible();
    
    // 모달 닫기
    await page.getByRole('button', { name: '닫기' }).first().click();
  });

  test('새 메모 작성 - 필수 필드 유효성 검사', async ({ page }) => {
    // When: "새 메모" 버튼 클릭
    await page.getByRole('button', { name: '새 메모' }).click();

    // When: 제목 없이 저장 시도
    await page.getByRole('button', { name: '저장하기' }).click();

    // Then: 경고 메시지 표시 (브라우저 alert 처리)
    page.on('dialog', async dialog => {
      expect(dialog.message()).toContain('제목과 내용을 모두 입력해주세요');
      await dialog.accept();
    });

    // When: 제목만 입력하고 저장 시도
    await page.getByRole('textbox', { name: '제목 *' }).fill('제목만 있는 메모');
    await page.getByRole('button', { name: '저장하기' }).click();

    // Then: 여전히 모달이 열려있어야 함 (저장되지 않음)
    await expect(page.getByText('새 메모 작성')).toBeVisible();
  });

  test('새 메모 작성 - 모달 닫기 기능', async ({ page }) => {
    // When: "새 메모" 버튼 클릭
    await page.getByRole('button', { name: '새 메모' }).click();
    await expect(page.getByText('새 메모 작성')).toBeVisible();

    // When: X 버튼으로 모달 닫기
    await page.locator('button').filter({ hasText: '×' }).click();
    
    // Then: 모달이 닫힘
    await expect(page.getByText('새 메모 작성')).not.toBeVisible();

    // When: 다시 모달 열기
    await page.getByRole('button', { name: '새 메모' }).click();
    await expect(page.getByText('새 메모 작성')).toBeVisible();

    // When: 취소 버튼으로 모달 닫기
    await page.getByRole('button', { name: '취소' }).click();
    
    // Then: 모달이 닫힘
    await expect(page.getByText('새 메모 작성')).not.toBeVisible();

    // When: 다시 모달 열고 ESC 키로 닫기
    await page.getByRole('button', { name: '새 메모' }).click();
    await expect(page.getByText('새 메모 작성')).toBeVisible();
    
    await page.keyboard.press('Escape');
    
    // Then: 모달이 닫힘
    await expect(page.getByText('새 메모 작성')).not.toBeVisible();
  });

  test('새 메모 작성 - 마크다운 에디터 기능', async ({ page }) => {
    // When: "새 메모" 버튼 클릭
    await page.getByRole('button', { name: '새 메모' }).click();

    // Given: 마크다운 콘텐츠
    const markdownContent = `# 테스트 제목

## 서브 제목

**굵은 텍스트**와 *이탤릭 텍스트*

- 리스트 항목 1
- 리스트 항목 2

\`\`\`javascript
console.log('코드 블록 테스트');
\`\`\`

> 인용구 테스트`;

    // When: 마크다운 에디터에 내용 입력
    await page.locator('textarea').fill(markdownContent);

    // Then: 미리보기에서 마크다운이 렌더링되는지 확인
    // 라이브 미리보기 모드에서 렌더링된 요소들 확인
    await expect(page.locator('h1').filter({ hasText: '테스트 제목' })).toBeVisible();
    await expect(page.locator('h2').filter({ hasText: '서브 제목' })).toBeVisible();
    await expect(page.locator('strong').filter({ hasText: '굵은 텍스트' })).toBeVisible();
    await expect(page.locator('em').filter({ hasText: '이탤릭 텍스트' })).toBeVisible();

    // 모달 닫기
    await page.getByRole('button', { name: '취소' }).click();
  });

  test('새 메모 작성 - 태그 관리 기능', async ({ page }) => {
    // When: "새 메모" 버튼 클릭
    await page.getByRole('button', { name: '새 메모' }).click();

    const tagInput = page.getByRole('textbox', { name: '태그를 입력하고 Enter를 누르세요' });

    // When: Enter 키로 태그 추가
    await tagInput.fill('태그1');
    await tagInput.press('Enter');
    await expect(page.getByText('#태그1')).toBeVisible();
    await expect(tagInput).toHaveValue(''); // 입력 필드가 비워졌는지 확인

    // When: 추가 버튼으로 태그 추가
    await tagInput.fill('태그2');
    await page.getByRole('button', { name: '추가' }).click();
    await expect(page.getByText('#태그2')).toBeVisible();
    await expect(tagInput).toHaveValue(''); // 입력 필드가 비워졌는지 확인

    // When: 중복 태그 추가 시도
    await tagInput.fill('태그1');
    await tagInput.press('Enter');
    // Then: 중복 태그는 추가되지 않음 (기존 태그1만 존재)
    expect(await page.getByText('#태그1').count()).toBe(1);

    // When: 태그 제거
    await page.locator('button').filter({ hasText: '×' }).first().click();
    // Then: 첫 번째 태그가 제거됨
    await expect(page.getByText('#태그1')).not.toBeVisible();
    await expect(page.getByText('#태그2')).toBeVisible(); // 두 번째 태그는 여전히 존재

    // 모달 닫기
    await page.getByRole('button', { name: '취소' }).click();
  });

  test('새 메모 작성 - 카테고리 선택 기능', async ({ page }) => {
    // When: "새 메모" 버튼 클릭
    await page.getByRole('button', { name: '새 메모' }).click();

    const categorySelect = page.getByLabel('카테고리');

    // Then: 기본 카테고리가 '개인'으로 설정되어 있는지 확인
    await expect(categorySelect).toHaveValue('personal');

    // When: 각 카테고리 옵션 테스트
    const categories = [
      { value: 'work', label: '업무' },
      { value: 'study', label: '학습' },
      { value: 'idea', label: '아이디어' },
      { value: 'other', label: '기타' },
      { value: 'personal', label: '개인' }
    ];

    for (const category of categories) {
      await categorySelect.selectOption(category.value);
      await expect(categorySelect).toHaveValue(category.value);
      
      // 선택된 옵션의 텍스트 확인
      const selectedOption = await categorySelect.locator('option:checked').textContent();
      expect(selectedOption).toContain(category.label);
    }

    // 모달 닫기
    await page.getByRole('button', { name: '취소' }).click();
  });
});