param()

$ErrorActionPreference = 'Stop'

function Fail([string]$message) {
    [Console]::Error.WriteLine($message)
    exit 1
}

$editor = $env:PLUGIN_EDITOR
if ([string]::IsNullOrWhiteSpace($editor)) {
    Fail 'No editor location configured.'
}
$editor = $editor.Trim()

$action = $env:PLUGIN_ACTION
$target = $env:PLUGIN_TARGET
$project = $env:PLUGIN_PROJECT
$dir = $env:PLUGIN_DIR
$name = $env:PLUGIN_NAME
$line = ''
$column = ''
$selectionStartLine = ''
$selectionStartColumn = ''
$selectionEndLine = ''
$selectionEndColumn = ''
if ($action -eq 'line') {
    $line = [string]$env:PLUGIN_LINE
    $column = [string]$env:PLUGIN_COLUMN
    $selectionStartLine = [string]$env:PLUGIN_SELECTION_START_LINE
    $selectionStartColumn = [string]$env:PLUGIN_SELECTION_START_COLUMN
    $selectionEndLine = [string]$env:PLUGIN_SELECTION_END_LINE
    $selectionEndColumn = [string]$env:PLUGIN_SELECTION_END_COLUMN
}

$argumentText = $env:PLUGIN_ARGS
if ([string]::IsNullOrWhiteSpace($argumentText)) { $argumentText = '' }

function Replace-Placeholder([string]$arg, [string]$placeholder, [string]$value) {
    if ([string]::IsNullOrEmpty($value)) {
        $arg = $arg.Replace(':' + $placeholder, '')
        return $arg.Replace($placeholder, '')
    }
    return $arg.Replace($placeholder, $value)
}

$finalArguments = New-Object System.Collections.ArrayList
foreach ($template in ($argumentText -split ';')) {
    $arg = $template.Trim()
    if ($arg.Length -eq 0) { continue }

    $arg = Replace-Placeholder $arg '${file:line}' $line
    $arg = Replace-Placeholder $arg '${file:column}' $column
    $arg = Replace-Placeholder $arg '${selection:startLine}' $selectionStartLine
    $arg = Replace-Placeholder $arg '${selection:startColumn}' $selectionStartColumn
    $arg = Replace-Placeholder $arg '${selection:endLine}' $selectionEndLine
    $arg = Replace-Placeholder $arg '${selection:endColumn}' $selectionEndColumn
    $arg = $arg.Replace('${file:path}', $target)
    $arg = $arg.Replace('${project:root}', $project)
    $arg = $arg.Replace('${file:dir}', $dir)
    $arg = $arg.Replace('${file:name}', $name)
    if ($arg.Length -eq 0) { continue }
    [void]$finalArguments.Add($arg)
}

$resolved = $null
if (Test-Path -LiteralPath $editor -PathType Leaf) {
    $resolved = (Resolve-Path -LiteralPath $editor).Path
} else {
    $command = Get-Command $editor -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { $resolved = $command.Source }
}
if (-not $resolved) {
    Fail ('Editor executable not found: ' + $editor)
}

function Quote-Argument([string]$value) {
    if ($value.Length -eq 0) { return '""' }
    if ($value -match '[\s"]') {
        return '"' + ($value -replace '"', '\"') + '"'
    }
    return $value
}

$argumentString = (@($finalArguments | ForEach-Object { Quote-Argument $_ }) -join ' ')
Start-Process -FilePath $resolved -ArgumentList $argumentString
exit 0
