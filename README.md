# Jump to External Editor

English · [简体中文](README.zh-CN.md)

Open files and folders in an external editor from Winc's context menus. The cursor entries pass the
caret line and column and the primary selection range so the editor opens at the right place.

## Requirements

The plugin starts these programs:

| Program      | Platform        | Used for                |
| ------------ | --------------- | ----------------------- |
| `sh`         | macOS and Linux | Running the jump script |
| `powershell` | Windows         | Running the jump script |

`sh` and Windows PowerShell come with the system. The configured editor executable must exist and
be found by its command name on `PATH` or by full path. Use **Browse** in the plugin settings to
pick it, or type its command name or path.

The plugin requires Winc 0.3.798 or later, which provides the cursor column and selection range
variables.

## Commands

| Command | What it does |
| ------- | ------------ |
| Open in External Editor | Opens the selected file from the file tree in the external editor. |
| Open in External Editor at Cursor Line | Opens the current file at the cursor line and column, or at the selection range, from the editor and tab menus. |
| Open Folder in External Editor | Opens the selected folder from the file tree in the external editor. |

**Where they appear.** Open in External Editor is in the file tree's file menu. Open in External
Editor at Cursor Line is in the editor menu and the tab menu. Open Folder in External Editor is in
the file tree's folder menu. All three run in the background and are available only for local
projects; the file entries save the current file first.

## Settings

| Setting | Values | Default |
| ------- | ------ | ------- |
| Editor location | A command name on `PATH` or a full path; **Browse** picks an executable | `zed`, and `Zed.exe` on Windows |
| Arguments | Arguments passed to the editor, separated by `;` | `${project:root} ; ${file:path}:${file:line}:${file:column}` |

**Editor location.** The automatic value is `zed`, and `Zed.exe` on Windows. Type another command
name or full path, or use **Browse** to pick an executable.

**Arguments.** Each `;`-separated segment becomes one argument, so spaces need no quoting. The
variables are the same ones Winc provides to plugin commands:

- `${file:path}`: the clicked file or folder path, or the current file.
- `${project:root}`: project root; empty for the folder entry.
- `${file:dir}`, `${file:name}`: the folder and name of the clicked item or current file.
- `${file:line}`, `${file:column}`: cursor line and column for the cursor entry; empty for the file and folder entries.
- `${selection:startLine}`, `${selection:startColumn}`: selection start line and column for the cursor entry; empty for the file and folder entries.
- `${selection:endLine}`, `${selection:endColumn}`: selection end line and column for the cursor entry; empty for the file and folder entries.

Lines and columns start at 1; columns count characters (Unicode scalar values) from the start of
the line. When nothing is selected, the selection equals the caret.

When a position variable is empty, a preceding `:` is removed, so
`${file:path}:${file:line}:${file:column}` becomes `${file:path}` in the file and folder entries.
Arguments that expand to empty are dropped. The editor is started directly, without a shell.

## Known limits

- Commands are available only in local projects; SSH and WSL remote projects hide them.
- The editor must be configured and found. Otherwise the background command fails with
  `Editor executable not found: <editor>` or `No editor location configured.`
- Only the variables listed above are expanded. Other Winc variables such as `${selection:text}`,
  `${files:paths}` and `${files:names}` are not.
- Arguments are split at `;` before variables are expanded; a `;` inside a substituted value is
  kept.
- On Windows the jump script runs with Windows PowerShell (`powershell`), not PowerShell 7
  (`pwsh`).
- Version 0.5.0 replaced the plugin's own `{path}` and `{line}` placeholders with Winc variable
  names; update saved Arguments that still use the old placeholders.
