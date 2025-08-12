import { test, expect } from '@playwright/test';
import { 
  navigateToMemoApp, 
  openNewMemoModal, 
  fillMemoForm, 
  saveMemo, 
  getMemoCount,
  TestData,
  handleAlert
} from './test-utils';

test.describe('메모 작성 기능 - 간단 버전', () => {
  test.beforeEach(async ({ page }) => {
    await navigateToMemoApp(page);
  });

  test('새 메모 작성 성공', async ({ page }) => {
    // Given: 초기 메모 개수 확인
    const initialCount = await getMemoCount(page);

    // When: 새 메모 작성
    await openNewMemoModal(page);
    
    await fillMemoForm(page, {
      title: '🧪 자동화 테스트 메모',
      content: '# 테스트 성공\n\n이 메모는 자동화 테스트로 생성되었습니다.',
      category: 'study',
      tags: ['자동화', 'Playwright']
    });
    
    await saveMemo(page);

    // Then: 메모가 성공적으로 생성됨
    await expect(page.getByText('🧪 자동화 테스트 메모')).toBeVisible();
    
    // 메모 개수가 증가했는지 확인
    const newCount = await getMemoCount(page);
    expect(newCount).toBe(initialCount + 1);
  });

  test('필수 필드 누락 시 경고 메시지', async ({ page }) => {
    await openNewMemoModal(page);

    // 제목 없이 저장 시도
    const alertPromise = handleAlert(page, '제목과 내용을 모두 입력해주세요');
    await page.getByRole('button', { name: '저장하기' }).click();
    await alertPromise;

    // 모달이 여전히 열려있어야 함
    await expect(page.getByText('새 메모 작성')).toBeVisible();
  });
});