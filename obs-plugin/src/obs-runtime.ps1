# SPDX-License-Identifier: GPL-2.0-or-later

function Get-PlaybackFileVersion([string]$Path) {
  if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Missing OBS runtime file: $Path" }
  $version = (Get-Item -LiteralPath $Path).VersionInfo
  return "$($version.FileMajorPart).$($version.FileMinorPart).$($version.FileBuildPart)"
}

function Get-PlaybackObsRuntime([string]$ObsPath, [string]$ObsMajor) {
  $obs = Get-PlaybackFileVersion (Join-Path $ObsPath 'bin/64bit/obs64.exe')
  $is33 = $obs.StartsWith('33.')
  $expectedCef = switch ($obs) {
    '32.2.2' { '127.145.7' }
    { $_ -in '33.0.0', '33.0.1' } { '150.0.20' }
    { $_ -in '33.0.2', '33.0.3' } { '150.0.30' }
    default { throw 'Supported OBS versions are 32.2.2 and 33.0.0 through 33.0.3.' }
  }
  if ($ObsMajor -and $obs.Split('.')[0] -ne $ObsMajor) {
    throw "OBS $obs does not match -ObsMajor $ObsMajor. Choose the matching -ObsMajor and -ObsPath."
  }
  if ((Get-PlaybackFileVersion (Join-Path $ObsPath 'bin/64bit/Qt6Core.dll')) -ne '6.11.1') {
    throw 'The selected OBS runtime must contain Qt 6.11.1.'
  }
  $browserPath = Join-Path $ObsPath $(if ($is33) {'core/obs-browser'} else {'obs-plugins/64bit'})
  if (!(Test-Path -LiteralPath (Join-Path $browserPath 'obs-browser.dll') -PathType Leaf)) {
    throw 'The matching OBS browser module is missing. Reinstall the complete supported OBS build.'
  }
  if ((Get-PlaybackFileVersion (Join-Path $browserPath 'libcef.dll')) -ne $expectedCef) {
    throw "OBS $obs requires CEF $expectedCef. Reinstall the complete supported OBS build."
  }
  return @{ IsObs33 = $is33; BrowserPath = $browserPath }
}
