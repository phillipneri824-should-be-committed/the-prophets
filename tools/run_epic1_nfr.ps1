param(
	[string]$GodotPath = "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
	[double]$DurationSeconds = 1800,
	[int]$ColdLaunchRuns = 3,
	[string]$EvidencePath = "res://_bmad-output/test-artifacts/nfr/epic1-proving-loop.json"
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path -LiteralPath $GodotPath)) {
	throw "Godot console executable not found: $GodotPath"
}

$coldLaunchMilliseconds = @()
for ($run = 0; $run -lt $ColdLaunchRuns; $run++) {
	$stopwatch = [Diagnostics.Stopwatch]::StartNew()
	& $GodotPath `
		--path $repo `
		--resolution 1920x1080 `
		--windowed `
		--rendering-method gl_compatibility `
		--script "res://tests/measure_cold_launch.gd"
	if ($LASTEXITCODE -ne 0) {
		throw "Cold-launch run $($run + 1) failed with exit code $LASTEXITCODE."
	}
	$stopwatch.Stop()
	$coldLaunchMilliseconds += [Math]::Round($stopwatch.Elapsed.TotalMilliseconds)
}

$processor = Get-CimInstance Win32_Processor | Select-Object -First 1
$system = Get-CimInstance Win32_ComputerSystem
$video = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty Name

& $GodotPath `
	--path $repo `
	--resolution 1920x1080 `
	--windowed `
	--rendering-method gl_compatibility `
	--script "res://tests/run_epic1_nfr.gd" `
	-- `
	"--duration-seconds=$DurationSeconds" `
	"--evidence=$EvidencePath"
$provingExitCode = $LASTEXITCODE

$reportPath = if ($EvidencePath.StartsWith("res://")) {
	Join-Path $repo ($EvidencePath.Substring(6) -replace '/', '\')
} else {
	$EvidencePath
}
$report = Get-Content -LiteralPath $reportPath -Raw | ConvertFrom-Json
$report | Add-Member -NotePropertyName "cold_launch_runs_ms" -NotePropertyValue $coldLaunchMilliseconds
$report | Add-Member -NotePropertyName "cold_launch_max_ms" -NotePropertyValue ($coldLaunchMilliseconds | Measure-Object -Maximum).Maximum
$report | Add-Member -NotePropertyName "cold_launch_pass" -NotePropertyValue (($coldLaunchMilliseconds | Measure-Object -Maximum).Maximum -lt 10000)
$report | Add-Member -NotePropertyName "overall_pass" -NotePropertyValue $(
	([bool]$report.correctness_pass) `
		-and ([bool]$report.performance_pass) `
		-and ([bool]$report.cold_launch_pass) `
		-and ($provingExitCode -eq 0)
)
$report | Add-Member -NotePropertyName "hardware" -NotePropertyValue ([ordered]@{
	cpu = $processor.Name
	ram_bytes = [uint64]$system.TotalPhysicalMemory
	gpu = $video
	resolution = "1920x1080"
	rendering_method = "gl_compatibility"
})
$report | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $reportPath -Encoding UTF8
Write-Output ($report | ConvertTo-Json -Depth 8)
if (-not [bool]$report.overall_pass) {
	throw "Epic 1 NFR gate failed; see $reportPath."
}
