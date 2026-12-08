param(
	[string]$GodotPath = "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
	[switch]$GodotFallback
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot

function Get-GrayboxSaveDirectories {
	$root = Join-Path $env:APPDATA "Godot\app_userdata"
	if (-not (Test-Path -LiteralPath $root)) {
		return @()
	}

	$matches = @()
	Get-ChildItem -LiteralPath $root -Directory | ForEach-Object {
		$candidate = Join-Path $_.FullName "graybox_saves"
		if (Test-Path -LiteralPath $candidate) {
			$matches += $candidate
		}
	}
	return $matches
}

function Clear-GrayboxSaveDirectory([string]$Directory) {
	if (-not (Test-Path -LiteralPath $Directory)) {
		Write-Output "Missing: $Directory"
		return 0
	}

	$removed = 0
	Get-ChildItem -LiteralPath $Directory -File -Force |
		Where-Object { $_.Name -match '^slot_\d+\.(json|tmp|previous)$' } |
		ForEach-Object {
			Remove-Item -LiteralPath $_.FullName -Force
			Write-Output "Removed $($_.FullName)"
			$removed++
		}

	if ($removed -eq 0) {
		Write-Output "No save artifacts in $Directory"
	} else {
		Write-Output "Cleared $removed file(s) from $Directory"
	}
	return $removed
}

$directories = @(Get-GrayboxSaveDirectories)
if ($directories.Count -eq 0) {
	Write-Output "No graybox_saves directories found under AppData\Godot\app_userdata."
} else {
	$total = 0
	foreach ($directory in $directories) {
		$total += Clear-GrayboxSaveDirectory $directory
	}
	Write-Output "Total removed: $total"
}

if ($GodotFallback) {
	if (-not (Test-Path -LiteralPath $GodotPath)) {
		throw "Godot console executable not found: $GodotPath"
	}
	& $GodotPath --headless --path $repo --script "res://tools/wipe_saves.gd"
	if ($LASTEXITCODE -ne 0) {
		throw "Godot wipe fallback failed with exit code $LASTEXITCODE."
	}
}

Write-Output "Done. Close the game before wiping if it is still running, then reopen the title screen."
