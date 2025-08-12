import { Page, expect } from '@playwright/test';

/**
 * 테스트 유틸리티 함수들
 */

/**
 * 메모 앱 페이지로 이동하고 로딩 완료까지 대기
 */
export async function navigateToMemoApp(page: Page) {
  await page.goto('/');
  await page.waitForLoadState('networkidle');
  
  // 메모 목록이 로드될 때까지 대기
  await expect(page.locator('text=총')).toBeVisible({ timeout: 10000 });
}

/**
 * 새 메모 작성 모달 열기
 */
export async function openNewMemoModal(page: Page) {
  await page.getByRole('button', { name: '새 메모' }).click();
  await expect(page.getByText('새 메모 작성')).toBeVisible();
}

/**
 * 메모 작성 폼 입력
 */
export async function fillMemoForm(page: Page, memoData: {
  title: string;
  content: string;
  category?: string;
  tags?: string[];
}) {
  // 제목 입력
  await page.getByRole('textbox', { name: '제목 *' }).fill(memoData.title);
  
  // 카테고리 선택
  if (memoData.category) {
    await page.getByLabel('카테고리').selectOption(memoData.category);
  }
  
  // 내용 입력
  await page.locator('textarea').fill(memoData.content);
  
  // 태그 추가
  if (memoData.tags && memoData.tags.length > 0) {
    const tagInput = page.getByRole('textbox', { name: '태그를 입력하고 Enter를 누르세요' });
    
    for (const tag of memoData.tags) {
      await tagInput.fill(tag);
      await tagInput.press('Enter');
      await expect(page.getByText(`#${tag}`)).toBeVisible();
    }
  }
}

/**
 * 메모 저장
 */
export async function saveMemo(page: Page) {
  await page.getByRole('button', { name: '저장하기' }).click();
  
  // 모달이 닫힐 때까지 대기
  await expect(page.getByText('새 메모 작성')).not.toBeVisible();
}

/**
 * 메모 개수 확인
 */
export async function getMemoCount(page: Page): Promise<number> {
  const countText = await page.locator('text=총').textContent();
  return parseInt(countText?.match(/\d+/)?.[0] || '0');
}

/**
 * 특정 카테고리의 메모 개수 확인
 */
export async function getCategoryMemoCount(page: Page, category: string): Promise<number> {
  try {
    const categoryOption = page.locator(`option:has-text("${category}")`);
    const optionText = await categoryOption.textContent();
    const match = optionText?.match(/\((\d+)\)/);
    return match ? parseInt(match[1]) : 0;
  } catch {
    return 0;
  }
}

/**
 * 메모 상세보기 모달 열기
 */
export async function openMemoDetail(page: Page, memoTitle: string) {
  await page.getByText(memoTitle).click();
  
  // 상세보기 모달이 열릴 때까지 대기
  await expect(page.locator('h1').filter({ hasText: memoTitle })).toBeVisible();
}

/**
 * 모달 닫기 (여러 방법 지원)
 */
export async function closeModal(page: Page, method: 'x-button' | 'cancel' | 'escape' | 'backdrop' = 'x-button') {
  switch (method) {
    case 'x-button':
      await page.locator('button').filter({ hasText: '×' }).first().click();
      break;
    case 'cancel':
      await page.getByRole('button', { name: '취소' }).click();
      break;
    case 'escape':
      await page.keyboard.press('Escape');
      break;
    case 'backdrop':
      // 모달 배경 클릭 (모달 외부 영역)
      await page.locator('.fixed.inset-0.bg-black.bg-opacity-50').click();
      break;
  }
}

/**
 * 검색 수행
 */
export async function searchMemos(page: Page, searchTerm: string) {
  const searchInput = page.getByRole('textbox', { name: '메모 검색' });
  await searchInput.fill(searchTerm);
  
  // 검색 결과가 업데이트될 때까지 잠시 대기
  await page.waitForTimeout(500);
}

/**
 * 필터 초기화
 */
export async function clearFilters(page: Page) {
  const clearButton = page.getByRole('button', { name: '필터 초기화' });
  if (await clearButton.isVisible()) {
    await clearButton.click();
  }
}

/**
 * 카테고리 필터 적용
 */
export async function filterByCategory(page: Page, category: string) {
  await page.getByLabel('전체 카테고리').selectOption(category);
  
  // 필터 결과가 업데이트될 때까지 잠시 대기
  await page.waitForTimeout(500);
}

/**
 * 메모 편집 모달 열기
 */
export async function openEditMemo(page: Page, memoTitle: string) {
  // 먼저 메모 상세보기 열기
  await openMemoDetail(page, memoTitle);
  
  // 편집 버튼 클릭
  await page.getByRole('button', { name: '편집' }).click();
  
  // 편집 모달이 열릴 때까지 대기
  await expect(page.getByText('메모 편집')).toBeVisible();
}

/**
 * 메모 삭제
 */
export async function deleteMemo(page: Page, memoTitle: string, confirm: boolean = true) {
  // 메모 상세보기 열기
  await openMemoDetail(page, memoTitle);
  
  // 삭제 버튼 클릭
  await page.getByRole('button', { name: '삭제' }).click();
  
  // 확인 대화상자 처리
  page.on('dialog', async dialog => {
    expect(dialog.message()).toContain('정말로 이 메모를 삭제하시겠습니까?');
    if (confirm) {
      await dialog.accept();
    } else {
      await dialog.dismiss();
    }
  });
}

/**
 * 브라우저 alert 대화상자 처리
 */
export function handleAlert(page: Page, expectedMessage?: string) {
  return new Promise<string>((resolve) => {
    page.once('dialog', async dialog => {
      const message = dialog.message();
      if (expectedMessage) {
        expect(message).toContain(expectedMessage);
      }
      await dialog.accept();
      resolve(message);
    });
  });
}

/**
 * 테스트 데이터 생성기
 */
export const TestData = {
  memo: {
    simple: {
      title: '간단한 테스트 메모',
      content: '이것은 테스트용 메모입니다.',
      category: 'personal',
      tags: ['테스트']
    },
    
    detailed: {
      title: '📝 상세한 테스트 메모',
      content: `# 상세 테스트 메모

## 개요
이것은 상세한 테스트용 메모입니다.

## 내용
- **굵은 텍스트**
- *이탤릭 텍스트*
- \`코드\`

### 코드 블록
\`\`\`javascript
console.log('Hello, World!');
\`\`\`

> 인용구 예시`,
      category: 'study',
      tags: ['상세테스트', 'Playwright', '마크다운']
    },
    
    korean: {
      title: '한글 제목 테스트 메모',
      content: '한글 내용이 포함된 테스트 메모입니다.\n줄바꿈도 테스트해봅니다.',
      category: 'work',
      tags: ['한글', '테스트']
    }
  }
};