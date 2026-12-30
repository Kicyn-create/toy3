param(
    [ValidateSet('phone', 'watch', 'pc')]
    [string[]]$Apps = @('phone', 'watch', 'pc'),
    [string]$Studio = "$env:ProgramFiles\Huawei\DevEco Studio"
)

$ErrorActionPreference = 'Stop'
$deviceTypes = @{ phone = 'phone'; watch = 'wearable'; pc = '2in1' }
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Assert-ToyPackage([string]$Client) {
    $file = Get-Item 'entry/build/default/outputs/default/entry-default-unsigned.hap'
    $archive = [IO.Compression.ZipFile]::OpenRead($file.FullName)
    try {
        $reader = [IO.StreamReader]::new($archive.GetEntry('module.json').Open())
        try { $profile = $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Dispose() }
        $module = $profile.module
        if ($profile.app.bundleName -ne "com.toy3.$Client" -or
            ($module.deviceTypes -join ',') -ne $deviceTypes[$Client] -or
            $module.mainElement -ne 'EntryAbility' -or
            'ohos.permission.MICROPHONE' -notin $module.requestPermissions.name -or
            $archive.GetEntry('ets/modules.abc').Length -lt 1) {
            throw "Unexpected package content for $Client"
        }
    } finally {
        $archive.Dispose()
    }
}

function Invoke-ToyBuild([string]$Target, [string]$Task) {
    & "$Studio\tools\hvigor\bin\hvigorw.bat" --mode module -p "module=entry@$Target" -p product=default -p buildMode=debug $Task --no-daemon
    if ($LASTEXITCODE -ne 0) { throw "Hvigor $Task failed for $Target in $PWD" }
}

$oldPath = $env:Path
$oldJava = $env:JAVA_HOME
$oldSdk = $env:DEVECO_SDK_HOME
try {
    $env:JAVA_HOME = "$Studio\jbr"
    $env:DEVECO_SDK_HOME = "$Studio\sdk"
    $env:Path = "$Studio\tools\node;$Studio\tools\ohpm\bin;$env:JAVA_HOME\bin;$oldPath"
    foreach ($client in $Apps) {
        Push-Location "$PSScriptRoot/../apps/$client"
        try {
            Write-Output "Checking $client"
            & "$Studio\tools\ohpm\bin\ohpm.bat" install
            if ($LASTEXITCODE -ne 0) { throw "Dependency install failed for $client" }
            Invoke-ToyBuild default assembleHap
            Assert-ToyPackage $client
            Invoke-ToyBuild ohosTest assembleHap
            Invoke-ToyBuild default test
            $report = Get-Content 'entry/.test/default/intermediates/test/coverage_data/test_result.txt' -Raw
            if ($report -notmatch 'Tests run: ([1-9]\d*), Failure: 0, Error: 0, Pass: \1, Ignore: 0') {
                throw "Missing or failed tests for $client. $report"
            }
            Write-Output "$client passed $($Matches[1]) local tests. Device tests compiled only."
        } finally { Pop-Location }
    }
} finally {
    $env:Path = $oldPath
    $env:JAVA_HOME = $oldJava
    $env:DEVECO_SDK_HOME = $oldSdk
}
