# Instala o Flux como plugin, ou atualiza por cima. As memórias e os ajustes continuam.
#   irm https://raw.githubusercontent.com/arthurgn1/flux-plugin-atualizacoes/main/instalar.ps1 | iex
# Para tirar:
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/arthurgn1/flux-plugin-atualizacoes/main/instalar.ps1))) -Tirar
param([switch]$Tirar)
# Só .NET aqui: num Windows que não deixa rodar scripts, Expand-Archive e Get-FileHash não abrem
& {
  param($tirar)
  $ErrorActionPreference = 'Stop'
  $de = if ($env:FLUX_PLUGIN_DE) { $env:FLUX_PLUGIN_DE } else { 'https://github.com/arthurgn1/flux-plugin-atualizacoes/releases/latest/download' }
  $pasta = Join-Path ([IO.Path]::GetTempPath()) ('flux-plugin-' + [Guid]::NewGuid().ToString('N'))
  try {
    if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem) { throw 'O Flux precisa do Windows 10 ou 11 de 64 bits.' }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    [void][IO.Directory]::CreateDirectory($pasta)
    $web = New-Object Net.WebClient
    if ($web.Proxy) { $web.Proxy.Credentials = [Net.CredentialCache]::DefaultNetworkCredentials }
    $web.Encoding = [Text.Encoding]::UTF8
    $v = $web.DownloadString("$de/versao.json") | ConvertFrom-Json
    if ($v.instalador.arquivo -notmatch '^[\w.-]+$') { throw 'Não consegui ler qual é a versão nova.' }
    Write-Host "Baixando o Flux $($v.versao)..."
    $zip = Join-Path $pasta 'flux.zip'
    $web.DownloadFile("$de/$($v.instalador.arquivo)", $zip)
    $sha = [Security.Cryptography.SHA512]::Create(); $f = [IO.File]::OpenRead($zip)
    try { $soma = [BitConverter]::ToString($sha.ComputeHash($f)).Replace('-', '') } finally { $f.Dispose() }
    if ($soma -ne $v.instalador.sha512) { throw 'O pacote baixado não confere. Nada foi instalado. Tente de novo.' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $aberta = Join-Path $pasta 'flux'
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $aberta)
    $opcoes = @(if ($tirar) { '--tirar' } elseif ($env:FLUX_PLUGIN_SEM_ABRIR) { '--sem-abrir' })
    $node = Join-Path $aberta 'node\node.exe'; $instalar = Join-Path $aberta 'instalar.mjs'
    if ([Console]::IsOutputRedirected) {
      # Rodado por um agente: aberto daqui, o motor herdaria a saída dele, e o agente só veria o fim quando o motor dormisse
      $diario = Join-Path $pasta 'diario.txt'
      $p = Start-Process $node -ArgumentList (@("`"$instalar`"", '--diario', "`"$diario`"") + $opcoes) -WindowStyle Hidden -PassThru
      [void]$p.Handle; $p.WaitForExit(); $codigo = $p.ExitCode
      if ([IO.File]::Exists($diario)) { Write-Host ([IO.File]::ReadAllText($diario).Trim()) }
    } else { & $node $instalar @opcoes; $codigo = $LASTEXITCODE }
    if ($codigo -eq 0 -and -not $tirar) { Write-Host 'Pronto. Feche e abra os agentes que você ligar no painel.' }
  } catch { Write-Host "Não deu certo: $($_.Exception.GetBaseException().Message)" -ForegroundColor Red }
  finally { try { if ([IO.Directory]::Exists($pasta)) { [IO.Directory]::Delete($pasta, $true) } } catch {} }
} $Tirar.IsPresent
