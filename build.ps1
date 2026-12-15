$lib=Get-Content "$PSScriptRoot/Astra.lua" -Raw -Encoding UTF8
$demo=Get-Content "$PSScriptRoot/Example.lua" -Raw -Encoding UTF8
$utf8=[Text.UTF8Encoding]::new($false)
[IO.File]::WriteAllText("$PSScriptRoot/Astra.lua",$lib,$utf8)
[IO.File]::WriteAllText("$PSScriptRoot/AstraDemo.lua",($lib.TrimEnd() -replace 'return Astra$','')+$demo,$utf8)
