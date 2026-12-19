#requires -Version 5.1
<#
.SYNOPSIS
Runs one stage of the authorised Wazuh FIM test.
.DESCRIPTION
Use an existing dedicated FIM-Lab directory. Run Create, Modify and Delete
separately and confirm the corresponding alert before continuing.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateSet('Create', 'Modify', 'Delete')]
    [string]$Stage,

    [string]$Directory = 'C:\FIM-Lab'
)

$ErrorActionPreference = 'Stop'
$folder = Get-Item -LiteralPath $Directory -Force
if ($folder -isnot [System.IO.DirectoryInfo] -or $folder.Name -ne 'FIM-Lab') {
    throw 'Use an existing, dedicated directory named FIM-Lab.'
}

for ($ancestor = $folder; $null -ne $ancestor; $ancestor = $ancestor.Parent) {
    if ($ancestor.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        throw 'The test directory and its ancestors must be ordinary directories.'
    }
}

$path = Join-Path $folder.FullName 'test.txt'
$encoding = [System.Text.Encoding]::ASCII
$original = "Hello`r`n"
$append = "Modified`r`n"

if ($Stage -eq 'Create') {
    if ($PSCmdlet.ShouldProcess($path, 'Create a new test file')) {
        $data = $encoding.GetBytes($original)
        $stream = [System.IO.File]::Open($path, 'CreateNew', 'Write', 'None')
        try {
            $stream.Write($data, 0, $data.Length)
        }
        finally {
            $stream.Dispose()
        }
    }
    return
}

$item = Get-Item -LiteralPath $path -Force
if ($item -isnot [System.IO.FileInfo] -or
    ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
    throw 'The test target must be an ordinary file.'
}

$expected = $original
if ($Stage -eq 'Delete') {
    $expected += $append
}

$expectedBytes = [Convert]::ToBase64String($encoding.GetBytes($expected))
$actualBytes = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($path))
if ($actualBytes -cne $expectedBytes) {
    throw 'The file contents do not match the expected state for this stage.'
}

if ($PSCmdlet.ShouldProcess($path, "$Stage the test file")) {
    if ($Stage -eq 'Modify') {
        [System.IO.File]::AppendAllText($path, $append, $encoding)
    }
    else {
        Remove-Item -LiteralPath $path
    }
}
