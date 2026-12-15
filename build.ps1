$ErrorActionPreference = 'Stop'
$lib = Get-Content "$PSScriptRoot/Astra.lua" -Raw -Encoding UTF8
$demo = Get-Content "$PSScriptRoot/Example.lua" -Raw -Encoding UTF8
if ($lib.TrimEnd() -notmatch '(?m)^return Astra\z') { throw 'Missing final return Astra' }
$source = ($lib.TrimEnd() -replace '(?m)^return Astra\z','') + $demo
[IO.File]::WriteAllText("$PSScriptRoot/AstraDemo.lua",$source.Replace("`r`n","`n"),[Text.UTF8Encoding]::new($false))
