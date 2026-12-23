param(
    [Parameter(Mandatory, Position=0)][string]$Listing,
    [string]$InputFile,
    [string]$ManagerDir = "$PSScriptRoot/../../RemoteTasks",
    [string]$Definition = "$PSScriptRoot/../vm/stack.pdsl",
    [switch]$Interactive
)

$ErrorActionPreference = 'Stop'
if ($Interactive -and $InputFile) { throw 'Use either -Interactive or -InputFile' }
if (!$env:Portable_RemoteTasks_Manager_Login -or !$env:Portable_RemoteTasks_Manager_Password) {
    throw 'Set Portable_RemoteTasks_Manager_Login and Portable_RemoteTasks_Manager_Password in this session'
}
$asm = (Resolve-Path -LiteralPath $Listing).Path
$def = (Resolve-Path -LiteralPath $Definition).Path
$bin = [IO.Path]::ChangeExtension($asm, '.ptptb')
if (!$Interactive) {
    if (!$InputFile) { $InputFile = "$PSScriptRoot/../vm/empty.in" }
    $stdinPath = (Resolve-Path -LiteralPath $InputFile).Path
}
$manager = (Resolve-Path -LiteralPath "$ManagerDir/Portable.RemoteTasks.Manager.exe").Path

function Start-RemoteJob([string]$task, [string[]]$parameters) {
    $reply = & $manager -ws -wsslib -s $task -id -w definitionFile $def archName stackvm @parameters
    if (($reply -join '') -notmatch '[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}') {
        throw "$task failed: $reply"
    }
    return $Matches[0]
}

function Save-RemoteResult($id, $name, $path) {
    $tmp = "$path.$id.tmp"
    $reply = & $manager -ws -wsslib -g $id -r $name -o $tmp
    if (!(Test-Path -LiteralPath $tmp -PathType Leaf)) {
        & $manager -ws -wsslib -g $id -r stdout.txt | Out-Host
        & $manager -ws -wsslib -g $id -r stderr.txt | Out-Host
        throw "Missing $name. $reply"
    }
    Move-Item -LiteralPath $tmp -Destination $path -Force
}

Push-Location $ManagerDir
try {
    $job = Start-RemoteJob Assemble @('asmListing', $asm)
    Save-RemoteResult $job 'out.ptptb' $bin
    $runArgs = @(
        'binaryFileToRun', $bin, 'codeRamBankName', 'code', 'ipRegStorageName', 'ip',
        'finishMnemonicName', 'hlt', 'stdinRegStName', 'inp', 'stdoutRegStName', 'outp')
    if ($Interactive) {
        & $manager -ws -wsslib -s ExecuteBinaryWithInteractiveInput -il -w definitionFile $def archName stackvm @runArgs
        if ($LASTEXITCODE) { throw "ExecuteBinaryWithInteractiveInput failed: $LASTEXITCODE" }
        return
    }
    $job = Start-RemoteJob ExecuteBinaryWithInput ($runArgs + @('inputFile', $stdinPath))
    Save-RemoteResult $job 'stdout.txt' "$asm.stdout"
    Save-RemoteResult $job 'stderr.txt' "$asm.stderr"
    if ((Get-Item -LiteralPath "$asm.stderr").Length) { throw [IO.File]::ReadAllText("$asm.stderr") }
    [Console]::Write([IO.File]::ReadAllText("$asm.stdout"))
} finally {
    Pop-Location
}

