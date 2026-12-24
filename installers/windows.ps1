# Installs or updates akaire for mpv on Windows:
#   irm https://raw.githubusercontent.com/akaire-dev/plugin-mpv/HEAD/installers/windows.ps1 | iex
#
# The new version is downloaded and unpacked beside the old one and only then takes its place, so
# a failure at any step leaves what was installed. Settings (script-opts/akaire.conf) are written
# only when there are none. Works in Windows PowerShell 5.1.
#
# Under `iex` this runs in the person's own session: the block keeps its variables out of it, and
# failures are thrown, since `exit` would close their window.
& {
	$ErrorActionPreference = 'Stop'
	# Its progress bar makes Windows PowerShell's downloads many times slower.
	$ProgressPreference = 'SilentlyContinue'
	[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

	$ReleaseUrl = 'https://github.com/akaire-dev/plugin-mpv/releases/latest/download'

	# mpv's config folder. Run in mpv's own folder, a portable install is found there.
	$Here = (Get-Location -PSProvider FileSystem).ProviderPath
	if ($env:MPV_CONFIG_DIR) {
		$ConfigDir = $env:MPV_CONFIG_DIR
	}
	elseif (Test-Path -LiteralPath (Join-Path $Here 'portable_config') -PathType Container) {
		$ConfigDir = Join-Path $Here 'portable_config'
	}
	elseif ((Split-Path $Here -Leaf) -eq 'portable_config') {
		$ConfigDir = $Here
	}
	elseif ($env:MPV_HOME) {
		$ConfigDir = $env:MPV_HOME
	}
	else {
		$ConfigDir = Join-Path $env:APPDATA 'mpv'
	}
	Write-Host "Тека налаштувань mpv: $ConfigDir"
	foreach ($Name in 'scripts', 'script-opts') {
		New-Item -ItemType Directory -Force -Path (Join-Path $ConfigDir $Name) | Out-Null
	}
	$ConfigDir = (Resolve-Path -LiteralPath $ConfigDir).ProviderPath
	$Target = Join-Path (Join-Path $ConfigDir 'scripts') 'akaire'
	$Conf = Join-Path (Join-Path $ConfigDir 'script-opts') 'akaire.conf'

	# A link leads to somebody's working copy: not ours to replace.
	$Installed = Get-Item -LiteralPath $Target -Force -ErrorAction SilentlyContinue
	if ($Installed -and ($Installed.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
		throw "$Target є посиланням; приберіть його, щоб встановити akaire."
	}

	# In the config folder, so that taking the old version's place is a rename.
	$Staging = Join-Path $ConfigDir ('.akaire-install.' + [Guid]::NewGuid().ToString('N'))
	$Old = Join-Path $Staging 'old'
	$New = Join-Path $Staging 'new'
	New-Item -ItemType Directory -Path $Staging | Out-Null
	try {
		Write-Host 'Завантаження…'
		$Zip = Join-Path $Staging 'akaire.zip'
		Invoke-WebRequest -UseBasicParsing -Uri "$ReleaseUrl/akaire.zip" -OutFile $Zip
		Expand-Archive -LiteralPath $Zip -DestinationPath $New
		$Script = Join-Path (Join-Path $New 'scripts') 'akaire'
		if (!(Test-Path -LiteralPath (Join-Path $Script 'main.lua') -PathType Leaf)) {
			throw 'В архіві немає скрипту akaire.'
		}

		if ($Installed) {
			Move-Item -LiteralPath $Target -Destination $Old
		}
		Move-Item -LiteralPath $Script -Destination $Target

		# The script works without this file, so failing to get it is not a failed install.
		if (!(Test-Path -LiteralPath $Conf)) {
			try {
				$NewConf = Join-Path $Staging 'akaire.conf'
				Invoke-WebRequest -UseBasicParsing -Uri "$ReleaseUrl/akaire.conf" -OutFile $NewConf
				Move-Item -LiteralPath $NewConf -Destination $Conf
			}
			catch {
				Write-Host 'Файл налаштувань завантажити не вдалося; akaire працюватиме зі звичайними.'
			}
		}
		Write-Host 'akaire встановлено. Перезапустіть mpv; Alt+a — меню субтитрів.'
	}
	finally {
		# Puts the old version back if the new one did not take its place.
		if ((Test-Path -LiteralPath $Old) -and !(Test-Path -LiteralPath $Target)) {
			Move-Item -LiteralPath $Old -Destination $Target
		}
		Remove-Item -LiteralPath $Staging -Recurse -Force -ErrorAction SilentlyContinue
	}
}
