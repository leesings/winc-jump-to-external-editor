# Changelog

## 0.6.0

- Move the plugin into `plugins/jump-to-external-editor` for Winc Registry publication.
- Adopt the v1 declarative manifest fields and the `leesings.jump-to-external-editor` id.

## 0.5.0

- Rename the plugin id from `winc-jump` to `winc-jump-to-external-editor`.
- Add README, README.zh-CN and the Apache 2.0 license.
- Use Winc's command variables directly in Arguments: `${file:path}`, `${project:root}`, `${file:dir}`, `${file:name}`, `${file:line}`, `${file:column}`, `${selection:startLine}`, `${selection:startColumn}`, `${selection:endLine}` and `${selection:endColumn}`, replacing the plugin's own placeholders; requires Winc 0.3.798 or later.

## 0.4.2

- Remove the cursor-line hint from the editor and tab context menu entry.

## 0.4.1

- Remove the folder arguments setting; the folder entry reuses Arguments with `{project}` and `{line}` empty.

## 0.4.0

- Add configurable **Arguments** and **Folder arguments** settings with placeholder expansion.

## 0.3.0

- Use generic external-editor menu and plugin names instead of Zed-specific names.
- Add the **Editor location** setting with platform defaults and a Browse picker.

## 0.2.0

- Configure the executable and arguments directly in plugin.json.
- Keep a single editor configuration with file, folder and cursor-line entries.

## 0.1.0

- First version.
