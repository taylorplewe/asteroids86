if (-not (Test-Path 'bin')) {
    Write-Output "'bin' directory not found, I will create it"
    New-Item -ItemType Directory -Path "bin"
}

if (
    -not (Get-Command "fasmg" -ErrorAction SilentlyContinue)
) {
    Write-Error "`"fasmg.exe`" was not found. Are they in your PATH?"
    Write-Output "`nhttps://flatassembler.net/"
    return
}

$gameName = "asteroids86"

fasmg src/main.s "bin/$gamename.exe" -i "include 'fasm2.inc'"

if ($LASTEXITCODE -ne 0) { return }

if ($args.Contains("run")) {
    & ".\bin\$gameName.exe"
}
