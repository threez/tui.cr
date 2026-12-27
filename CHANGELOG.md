# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.5.4] - 2026-12-27

### Fixed

- Typed and pasted non-ASCII characters were split into one garbage character
  per UTF-8 byte.
- Shift+Tab never worked (`\e[Z` was not recognized), nor did Home/End in tmux,
  screen, rxvt and on the Linux console.
- Control characters and invalid UTF-8 in displayed text no longer corrupt the
  screen or crash.
- Crash when the terminal is too small for a pane (e.g. narrower than the left
  pane of a `SplitWindow`) or an `InputField`.
- `InputField` ignored pasted text; it is now inserted with line breaks replaced
  by spaces.
- `DetailView` could not scroll to the end of soft-wrapped values, and crashed or
  hung when the terminal was barely wider than the label column.
- `TextEdit`: moving down from column 0 of a wrapped line showed the cursor at
  the end of the row it came from.
- `Grid`: PageUp, PageDown and the mouse wheel scrolled for one blank frame and
  then jumped back to the focused child.
- `ListView`: canceling a filter with Esc moved the cursor to the top without
  scrolling there.
- `HSplit.full_screen_scrollables` ignored `left_ratio` after a resize.
- Markdown: underscores inside words (`snake_case_name`) and freestanding `*`
  (`2 * 3 * 4`) were dropped as emphasis markers.
- Markdown: code fences with several words after the language, or with more than
  three backticks, are recognized; a line consisting of an inline triple-backtick
  span no longer turns the rest of the document into code.
- Markdown: numbered headings wrap within the width instead of being cut off, and
  `list_bullet_glyphs` and `quote_indent_step` take effect.
- Ctrl-C killed the app without restoring the terminal, leaving the shell in the
  alternate screen without echo. It now ends `Runtime#run` as documented; Ctrl-Z
  and Ctrl-\ no longer act as signals either. The original terminal settings
  are restored on exit.
- `ArrayDetailSource.define` ignored `suffix:` on lines inside a `toggle`.
- `Validation.valid_time?` accepted any text after a valid date, such as
  `2024-01-15 99:99:99`.

## [0.5.1] - 2026-10-11

### Changed

- Bumped the `ameba` development dependency from `~> 1.6` to `~> 1.7`.
- Restructured CI into separate `lint` (format check, ameba, compile check)
  and `test` (specs on Linux and macOS) jobs, with dependency caching.

### Fixed

- Resolved ameba 1.7 lint findings (`Lint/ElseNil`, `Lint/UnneededDisableDirective`,
  `Style/RedundantNilInControlExpression`, `Style/RedundantBegin`,
  `Style/HeredocIndent`) without changing any public API.
