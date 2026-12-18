# winc-jump-to-external-editor

Opens files and folders in an external editor from Winc's context menus.

## Entries

- File tree file: **Open in External Editor** runs `<editor> <arguments>` with `${project:root}` set and `${file:line}`, `${file:column}` and the selection variables empty.
- File tree folder: **Open Folder in External Editor** runs `<editor> <arguments>` with `${project:root}`, `${file:line}`, `${file:column}` and the selection variables empty.
- Editor and tab menus: **Open in External Editor at Cursor Line** runs `<editor> <arguments>` with `${file:line}`, `${file:column}` and the selection variables set.

The cursor entry receives the caret's line and column and the primary selection's start and end positions from Winc (`${file:line}`, `${file:column}`, `${selection:startLine}`, `${selection:startColumn}`, `${selection:endLine}`, `${selection:endColumn}`). When nothing is selected, the selection equals the caret. Lines and columns start at 1, and columns count characters (Unicode scalar values) from the start of the line.

## Configuration

Open **Settings → Plugins → Jump to External Editor**:

- **Editor location** (`editor`): command name on `PATH` or full path to the target editor executable, with a **Browse** entry to pick a file. The automatic value is `zed`, and `Zed.exe` on Windows.
- **Arguments** (`args`): arguments passed to the editor, separated by `;`. Each segment becomes one argument, so spaces need no quoting. Default: `${project:root} ; ${file:path}:${file:line}:${file:column}`.

Variables (the same ones Winc provides to plugin commands):

- `${file:path}`: the clicked file or folder path, or the current file.
- `${project:root}`: project root (empty for the folder entry).
- `${file:dir}`: the folder of the clicked file or folder, or of the current file.
- `${file:name}`: the name of the clicked file or folder, or of the current file.
- `${file:line}`: cursor line for the cursor entry; empty for file and folder entries.
- `${file:column}`: cursor column for the cursor entry; empty for file and folder entries.
- `${selection:startLine}`, `${selection:startColumn}`: selection start line and column for the cursor entry; empty for file and folder entries.
- `${selection:endLine}`, `${selection:endColumn}`: selection end line and column for the cursor entry; empty for file and folder entries.

When a position variable (`${file:line}`, `${file:column}`, `${selection:startLine}`, `${selection:startColumn}`, `${selection:endLine}`, `${selection:endColumn}`) is empty, a preceding `:` is removed, so `${file:path}:${file:line}:${file:column}` becomes `${file:path}` when both are empty. Arguments that expand to empty are dropped. The editor is started directly, without a shell.

## Requirements

- The configured editor executable must exist.
- The plugin uses `sh` on macOS and Linux, and `powershell` on Windows.

## Platforms

macOS, Linux and Windows
