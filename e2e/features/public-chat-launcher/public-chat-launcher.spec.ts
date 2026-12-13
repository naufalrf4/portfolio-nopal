import { describe, expect, test } from 'bun:test';
import { chromium } from 'playwright';
import { env } from '../../helpers/env';
import { available } from '../../helpers/services';
export { manifest } from './manifest';

const ready = await available('public');
const home = new URL('/', env.PUBLIC_URL).href;

describe.if(ready)('Public chat launcher', () => {
  test('links to the full chat on small screens and opens a panel on desktop', async () => {
    const executablePath = process.env.CHROME_BIN;
    const browser = await chromium.launch(executablePath ? { executablePath } : {});
    try {
      const page = await browser.newPage({
        viewport: { width: 320, height: 568 },
        reducedMotion: 'reduce',
      });
      await page.route('**/api/analytics*', (route) => route.fulfill({ json: {} }));
      // Inspect the server-rendered link before any chat client code can run.
      await page.route('**/*ChatWidget*', (route) => route.abort());
      await page.goto(home, { waitUntil: 'domcontentloaded' });
      const launcher = page.getByRole('link', { name: 'Open AI Assistant' });
      const toggle = page.getByRole('button', { name: 'Open chat', exact: true });
      const input = page.getByRole('textbox', { name: 'Chat message input' });
      const nav = page.getByRole('navigation', { name: 'Main', exact: true });
      const navTop = await nav.evaluate((el) => el.getBoundingClientRect().top);
      expect(await launcher.evaluate((el) => getComputedStyle(el).position)).toBe('fixed');
      expect(await launcher.evaluate((el) => el.getBoundingClientRect().bottom)).toBeLessThan(
        navTop
      );
      await launcher.click();
      await page.waitForURL(new URL('/ai-chatbot', home).href);
      expect(await launcher.isVisible()).toBe(false);
      expect(await input.evaluate((el) => el.getBoundingClientRect().bottom)).toBeLessThan(navTop);
      const send = page.getByRole('button', { name: 'Send message' });
      expect(await send.evaluate((el) => el.getBoundingClientRect().right)).toBeLessThanOrEqual(
        320
      );

      await page.setViewportSize({ width: 1024, height: 720 });
      await page.goto(home, { waitUntil: 'domcontentloaded' });
      expect(await toggle.isVisible()).toBe(false);
      await page.unroute('**/*ChatWidget*');
      await page.reload({ waitUntil: 'domcontentloaded' });
      await toggle.click();
      await input.waitFor({ state: 'visible' });
      expect(page.url()).toBe(home);
      await page.setViewportSize({ width: 1023, height: 720 });
      await launcher.waitFor({ state: 'visible' });
      // CSS hides the panel immediately. Wait for the exit animation to unmount it.
      await page.locator('input[aria-label="Chat message input"]').waitFor({ state: 'detached' });
      await page.setViewportSize({ width: 1024, height: 720 });
      await toggle.waitFor({ state: 'visible' });
      expect(await input.isVisible()).toBe(false);
    } finally {
      await browser.close();
    }
  }, 30000);
});

if (!ready) {
  test.skip(`Public chat launcher skipped: not reachable at ${env.PUBLIC_URL}`, () => {});
}
