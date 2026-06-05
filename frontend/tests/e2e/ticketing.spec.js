import { test, expect } from '@playwright/test';

test.describe('High-Concurrency Ticketing', () => {
  test('happy path: login, wait room, seat selection, checkout, and issued ticket', async ({ page }) => {
    await page.goto('/');

    await page.getByRole('textbox', { name: /email/i }).fill('user@test.com');
    await page.getByLabel(/password/i).fill('StrongPassword123!');
    await page.getByRole('button', { name: /sign in|login/i }).click();

    await expect(page.getByText(/virtual waiting room/i)).toBeVisible();
    await expect(page.getByText(/virtual waiting room/i)).toBeHidden();

    await page.getByRole('button', { name: /seat a-01/i }).click();
    await page.getByRole('button', { name: /proceed to checkout/i }).click();

    await page.getByRole('textbox', { name: /card number/i }).fill('4111111111111111');
    await page.getByRole('textbox', { name: /card holder/i }).fill('Test User');
    await page.getByRole('textbox', { name: /expiry/i }).fill('12/30');
    await page.getByRole('textbox', { name: /cvv/i }).fill('123');
    await page.getByRole('button', { name: /pay now/i }).click();

    await expect(page.getByText('TICKET_ISSUED')).toBeVisible();
    await expect(page.getByLabel(/qr code/i)).toBeVisible();
  });

  test('reactive behavior: cart expires after 10 minutes and 1 second', async ({ page }) => {
    await page.clock.install({ time: new Date('2026-06-04T10:00:00.000Z') });
    await page.goto('/checkout');

    await expect(page.getByText('10:00')).toBeVisible();

    await page.clock.fastForward((10 * 60 + 1) * 1000);

    await expect(page).toHaveURL(/\/$/);
    await expect(page.getByRole('heading', { name: /ticketing platform/i })).toBeVisible();
  });

  test('visual integration with Tailwind for unavailable seats and alerts', async ({ page }) => {
    await page.goto('/seats');

    const unavailableSeat = page.getByRole('button', { name: /seat a-02/i });
    await expect(unavailableSeat).toHaveClass(/bg-red-500/);
    await expect(unavailableSeat).toHaveClass(/opacity-50/);

    const checkoutAlert = page.getByRole('alert');
    await expect(checkoutAlert).toHaveClass(/border-red-500/);
    await expect(checkoutAlert).toHaveClass(/text-red-700/);
  });
});
