import { describe, expect, test } from 'bun:test';
import { chromium } from 'playwright';
import { env } from '../../helpers/env';
import { available } from '../../helpers/services';
export { manifest } from './manifest';

const ready = await available('public');

describe.if(ready)('Public analytics privacy', () => {
  test('guestbook callbacks and signed links stay private in analytics', async () => {
    const executablePath = process.env.CHROME_BIN;
    const browser = await chromium.launch(executablePath ? { executablePath } : {});
    try {
      const page = await browser.newPage();
      const home = new URL('/', env.PUBLIC_URL).href;
      const callback =
        home +
        '?guestbook_sync=1&guestbook_token=secret-token&guestbook_email=secret-email&guestbook_name=secret-name&guestbook_image=secret-image#guestbook';
      const signed =
        '/private-file?X-Amz-Signature=secret-signature&X-Amz-Credential=secret-key#secret-fragment';
      const endpoint = '**/api/analytics*';
      await page.route(endpoint, (route) => route.fulfill({ json: {} }));

      async function capture(action: () => Promise<unknown>) {
        const [request] = await Promise.all([
          page.waitForRequest(endpoint, { timeout: 5000 }),
          action(),
        ]);
        expect(request.url()).toBe(home + 'api/analytics');
        expect(request.method()).toBe('POST');
        expect(await request.headerValue('referer')).toBeNull();
        expect(request.postData()).not.toMatch(/guestbook_|X-Amz-|X-Goog-|secret-|#guestbook/i);
        return request.postDataJSON();
      }

      const view = await capture(() => page.goto(callback, { waitUntil: 'domcontentloaded' }));
      expect(view).toMatchObject({ eventType: 'pageview', entityId: '/', data: { url: home } });

      // Restore the callback after hydration so its normal cleanup cannot mask leaks.
      const button = await capture(() =>
        page.evaluate((url) => {
          history.replaceState(history.state, '', url);
          const trigger = document.createElement('button');
          trigger.dataset.analyticsButton = '';
          trigger.dataset.entityId = '/action?guestbook_token=secret-id';
          trigger.dataset.entityLabel = '/file?X-Goog-Signature=secret-label';
          trigger.textContent = 'Test action';
          document.body.append(trigger);
          trigger.click();
        }, callback)
      );
      expect(button).toMatchObject({
        entityType: 'button',
        entityId: '/action',
        data: { url: home, label: '/file' },
      });

      const label = 'Data: C#.NET API · C++/C# · Issue #42 · #1 Pick';
      const labeled = await capture(() =>
        page.evaluate((label) => {
          const trigger = document.createElement('button');
          trigger.dataset.analyticsButton = '';
          trigger.dataset.entityId = label;
          trigger.dataset.entityLabel =
            label + ' /demo?X-Amz-Signature=secret-label#secret-fragment';
          document.body.append(trigger);
          trigger.click();
        }, label)
      );
      expect(labeled).toMatchObject({ entityId: label, data: { label: label + ' /demo' } });

      for (const label of ['empty', 'text', 'aria']) {
        const link = await capture(() =>
          page.evaluate(
            ({ href, label }) => {
              const anchor = document.createElement('a');
              anchor.href = href;
              if (label === 'text') anchor.textContent = anchor.href;
              if (label === 'aria') anchor.setAttribute('aria-label', anchor.href);
              anchor.addEventListener('click', (event) => event.preventDefault());
              document.body.append(anchor);
              anchor.click();
            },
            { href: signed, label }
          )
        );
        const url = home + 'private-file';
        expect(link).toMatchObject({
          entityType: 'link',
          entityId: url,
          data: { url, label: url },
        });
      }
    } finally {
      await browser.close();
    }
  }, 20000);
});

if (!ready) {
  test.skip(`Public analytics privacy skipped: not reachable at ${env.PUBLIC_URL}`, () => {});
}
