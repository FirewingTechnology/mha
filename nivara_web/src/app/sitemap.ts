import type { MetadataRoute } from 'next';

export default function sitemap(): MetadataRoute.Sitemap {
  const baseUrl = 'https://nivara.in';
  const routes = [
    '',
    '/experts',
    '/about',
    '/pricing',
    '/enterprise',
    '/hospitals',
    '/corporate',
    '/faq',
    '/contact',
    '/trust',
    '/security',
    '/privacy',
    '/terms',
    '/refund',
  ];
  return routes.map((route) => ({
    url: `${baseUrl}${route}`,
    lastModified: new Date(),
    changeFrequency: 'weekly',
    priority: route === '' ? 1 : 0.7,
  }));
}
