# Changelog

## 0.1.0 (unreleased)

- Write Rex blocks in Blood: a plugin generator, `install` and `uninstall`, inspired by RexKit's `rexkit-block`.
- Declared actions: each is a key, a Rex method and an event. Every block has `ui` and `read`.
- A view description drawn with Rex's components: lists, tabs, search, fields, documents, key hints, prompts and a choice list.
- Markdown documents are rendered: headings, emphasis, inline code, links, lists, quotes, code blocks and tables, reflowed to the block's width.
- A counter example, a projects browser sample (`examples/bloodpool`), and a guide to declarative blocks.
- Native Blood UI blocks (`rexkit-native`): the program is the Rex plugin itself, with every control callable. Relies on an undocumented protocol.
- A dashboard example built with PoraUI, an external component library (`examples/poraui`).
- A sample that browses pi sessions and their pi-subagents runs (`examples/pi-sessions`).
