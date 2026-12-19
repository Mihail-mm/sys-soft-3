param(
    [string]$Compiler = "$PSScriptRoot/../cmake-build-debug/lab3.exe",
    [ValidateSet('calc','fib','echo','io','ops','program','smoke')]
    [string[]]$Cases = @('calc','fib','echo','io','ops','program','smoke')
)

$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot/.."
try {
    New-Item -ItemType Directory -Force out | Out-Null
    foreach ($case in $Cases) {
        Write-Host "Checking $case"
        $listing = "out/$case.asm"
        $inputPath = "examples/$case.in"
        $expected = "examples/$case.expected"
        if ($case -eq 'smoke') {
            $listing = 'vm/smoke.asm'
            $inputPath = 'vm/smoke.in'
            $expected = 'results/smoke.txt'
        } else {
            $sources = @("examples/$case.txt")
            if ($case -eq 'program') {
                $sources = @('examples/program/main.txt','examples/program/math.txt','examples/program/util.txt')
                $expected = 'examples/program/program.expected'
            }
            if ($case -in 'program','ops') { $inputPath = 'vm/empty.in' }
            & $Compiler -o $listing @sources
            if ($LASTEXITCODE) { throw "Compilation failed for $case" }
        }
        & "$PSScriptRoot/run.ps1" $listing -InputFile $inputPath
        $actual = [IO.File]::ReadAllText((Resolve-Path "$listing.stdout").Path)
        $reference = [IO.File]::ReadAllText((Resolve-Path $expected).Path)
        if ($actual.Replace("`r`n","`n") -cne $reference.Replace("`r`n","`n")) {
            throw "Output mismatch: compare $listing.stdout and $expected"
        }
        Write-Host " PASS $case"
    }
} finally {
    Pop-Location
}
