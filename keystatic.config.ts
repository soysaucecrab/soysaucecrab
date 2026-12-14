import { config, fields, collection } from '@keystatic/core';
import { createElement } from 'react';

// Local mode: the admin UI runs during `astro dev` at /keystatic and writes
// Markdoc (.mdoc) straight into the repo. Commit + push to publish.
export default config({
  storage: { kind: 'local' },
  ui: {
    brand: {
      name: 'zinu.kim',
      mark: () =>
        createElement('img', {
          src: '/favicon.svg',
          alt: '',
          width: 24,
          height: 24,
          style: { display: 'block', borderRadius: 4 },
        }),
    },
  },
  collections: {
    blog: collection({
      label: 'Blog',
      slugField: 'title',
      path: 'src/content/blog/*',
      format: { contentField: 'content' },
      schema: {
        title: fields.slug({ name: { label: 'Title' } }),
        date: fields.date({ label: 'Date', defaultValue: { kind: 'today' } }),
        description: fields.text({ label: 'Description', multiline: true }),
        category: fields.select({
          label: 'Category',
          options: [
            { label: '연구', value: '연구' },
            { label: '개발', value: '개발' },
            { label: '논문리뷰', value: '논문리뷰' },
            { label: '일상', value: '일상' },
            { label: '생각', value: '생각' },
          ],
          defaultValue: '연구',
        }),
        tags: fields.array(fields.text({ label: 'Tag' }), {
          label: 'Tags',
          itemLabel: (props) => props.value,
        }),
        draft: fields.checkbox({
          label: 'Draft — hidden from the live site (uncheck to publish)',
          defaultValue: false,
        }),
        content: fields.markdoc({
          label: 'Content',
          options: {
            image: {
              directory: 'public/blog/images',
              publicPath: '/blog/images/',
            },
          },
        }),
      },
    }),
  },
});
