import { describe, expect, test } from 'bun:test';
import { env } from '../../helpers/env';
import { probe } from '../../helpers/http';
import { available } from '../../helpers/services';
export { manifest } from './manifest';

const ready = await available('ngl');

describe.if(ready)('NGL indexing', () => {
  test('allows crawling and indexes only the landing page', async () => {
    const home = await probe(env.NGL_URL + '/');
    expect(home.status).toBe(200);
    expect(home.headers.get('x-robots-tag')).toBeNull();
    expect(home.text).toContain('name="robots" content="index, follow"');
    expect(home.text).toContain('rel="canonical" href="https://ngl.naufalrf.net/"');

    const robots = await probe(env.NGL_URL + '/robots.txt');
    expect(robots.status).toBe(200);
    expect(robots.text).toMatch(/^Allow: \/$/m);
    expect(robots.text).not.toMatch(/^Disallow: \/$/m);

    const missing = await probe(env.NGL_URL + '/not-public');
    expect(missing.status).toBe(404);
    expect(missing.text).toContain('name="robots" content="noindex, nofollow"');
    expect(missing.text).not.toContain('rel="canonical"');
    expect(missing.headers.get('x-robots-tag')).toBe('noindex, nofollow');

    // A native action failure returns HTML with a non-2xx status and no page.error.
    const invalid = await probe(env.NGL_URL + '/', {
      method: 'POST',
      headers: {
        origin: new URL(env.NGL_URL).origin,
        accept: 'text/html',
        'content-type': 'application/x-www-form-urlencoded',
      },
      body: 'content=',
    });
    expect(invalid.status).toBe(422);
    expect(invalid.text).toContain('<title>NaufalRF NGL</title>');
    expect(invalid.headers.get('x-robots-tag')).toBe('noindex, nofollow');
    expect(invalid.text).toContain('name="robots" content="noindex, nofollow"');
    expect(invalid.text).not.toContain('rel="canonical"');
    expect(invalid.text).not.toContain('property="og:url"');

    const api = await probe(env.NGL_URL + '/api/analytics');
    expect(api.status).toBe(405);
    expect(api.headers.get('x-robots-tag')).toBe('noindex, nofollow');
  }, 20000);
});

if (!ready) {
  test.skip(`NGL indexing skipped: not reachable at ${env.NGL_URL}`, () => {});
}
