import { config, fields, collection } from '@keystatic/core';

// Local mode: the admin UI runs during `astro dev` at /keystatic and writes
// Markdoc (.mdoc) straight into the repo. Commit + push to publish.
export default config({
  storage: { kind: 'local' },
  ui: { brand: { name: 'zinu.kim' } },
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
            { label: 'Research', value: 'Research' },
            { label: 'Notes', value: 'Notes' },
            { label: 'Dev', value: 'Dev' },
          ],
          defaultValue: 'Notes',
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
