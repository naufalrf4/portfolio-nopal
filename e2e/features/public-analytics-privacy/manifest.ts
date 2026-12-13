import type { FeatureManifest } from '../manifest';

export const manifest: FeatureManifest = {
  name: 'public-analytics-privacy',
  services: ['public'],
  description: 'public analytics strips guestbook and signed URL query parameters',
};
