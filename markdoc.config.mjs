import { defineMarkdocConfig, component } from '@astrojs/markdoc/config';

export default defineMarkdocConfig({
  nodes: {
    // Fenced blocks: ```math -> KaTeX display, everything else -> Shiki code.
    fence: {
      render: component('./src/components/MarkdocFence.astro'),
      attributes: {
        content: { type: String, render: true, required: true },
        language: { type: String, render: true },
      },
    },
    // Text runs: turn inline $...$ into KaTeX.
    text: {
      render: component('./src/components/MarkdocText.astro'),
      attributes: {
        content: { type: String, render: true, required: true },
      },
    },
  },
});
