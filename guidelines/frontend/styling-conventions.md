# Styling Conventions (antd)

## Use the Component Library First

- Build UI with antd components (`Layout`, `Table`, `Form`, `Modal`, `Space`, `Flex`,
  `Typography`) before writing custom markup or CSS.
- Forms use `Form` + `Form.Item` rules for validation; mirror backend limits (e.g. name length).

## Theme Tokens, Not Hardcoded Values

- Global look is set once in `ConfigProvider` `theme` (`token`, `components`).
- No hardcoded colors (`#e2e8f0`, `rgb(...)`) or magic spacing in components. Read tokens with
  `theme.useToken()` when a custom style needs them.
- New recurring colors or sizes are added to the theme config, then reused.

## Custom CSS

- Keep it minimal: layout tweaks via antd props (`gap`, `align`, `style` on `Flex`) first.
- When needed, use CSS modules (`Component.module.css`) colocated with the component; no global
  selectors overriding antd internals (`.ant-*`) unless unavoidable and commented.
- Global styles only in one entry stylesheet.

## Responsive

- Use antd `Grid` (`Row` / `Col` breakpoints) or `Grid.useBreakpoint()`; mobile-first.
- Tables: set `scroll={{ x: true }}` or switch to a list layout on small screens.

## Accessibility

- Semantic elements; every input has a label (`Form.Item label`).
- Icon-only buttons get `aria-label`.
- Check keyboard navigation and visible focus on new flows.

## Feedback

- Use `message` / `notification` from `App.useApp()` (not the static functions) so they pick up
  the theme.
