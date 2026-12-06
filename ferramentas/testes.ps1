# Bíblia Traduzida - Android 1.1: testes por script (rode depois de montar o APK).
#  1. Capturas da tela no Edge (o WebView do Android usa o mesmo motor): celular 412x915, claro e escuro, Sobre.
#  2. Texto do Copiar (João 3:16 marcado e Lucas 17 inteiro), conferido com o formato do site,
#     e o "lembrar o último capítulo".
#  3. APK: a tela dentro do APK é igual à pasta ui\ deste repositório.
#  4. Palavras proibidas nos textos do app, no README e no RELEASE.md = 0.
#  5. (1.1) Ícone e título do topo abrem o Início; Gênesis 1:3 com a vírgula depois da aspa; GitHub do app no Sobre.
# Saída: release-1.1\_capturas\ e release-1.1\_capturas\resultado-testes.txt (fora do git)
# Uso (na pasta deste repositório): powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
$ErrorActionPreference = 'Continue'
$raiz  = Split-Path -Parent $PSScriptRoot
$out   = Join-Path $raiz 'release-1.1\_capturas'
New-Item -ItemType Directory -Force $out | Out-Null
$edge  = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$perfil = Join-Path $env:TEMP 'traduzida-android-edge-perfil'
$moldura = 'file:///' + ((Join-Path $PSScriptRoot 'moldura-celular.html') -replace '\\', '/')
$base  = 'file:///' + ((Join-Path $raiz 'ui\index.html') -replace '\\', '/')
$log = New-Object Collections.Generic.List[string]
function L($s) { $log.Add($s); $s }

# ---------- 1. Capturas no Edge (tamanho de celular) ----------
$telas = [ordered]@{
  '01-genesis-1'        = '?tema=claro&cap=1-1'
  '02-salmos-23'        = '?tema=claro&cap=19-23'
  '03-joao-3-marcado'   = '?tema=claro&cap=43-3&marcar=16'
  '04-apocalipse-22'    = '?tema=claro&cap=66-22'
  '05-lucas-17-36-vazio' = '?tema=claro&cap=42-17&marcar=36'
  '06-escuro-joao-3'    = '?tema=escuro&cap=43-3'
  '07-livros'           = '?tema=claro&livros=1&cap=43-3'
  '08-capitulos'        = '?tema=claro&caps=1&cap=19-23'
  '09-sobre'            = '?tema=claro&sobre=1'
  '10-sobre-escuro'     = '?tema=escuro&sobre=1'
  '12-inicio-de-mateus' = '?tema=claro&inicio=1&cap=40-1'
  '13-mateus-1'         = '?tema=claro&cap=40-1'
}
foreach ($cor in 'padrao','azul','vinho','verde') {
  foreach ($modo in 'claro','escuro') { $telas["11-cor-$cor-$modo"] = "?tema=$modo&cor=$cor&cap=19-23" }
}
foreach ($t in $telas.Keys) {
  $url = $moldura + '?' + [uri]::EscapeDataString($base + $telas[$t])
  $png = Join-Path $out "celular-$t.png"
  & $edge --headless --disable-gpu --hide-scrollbars --user-data-dir="$perfil" --allow-file-access-from-files `
    --virtual-time-budget=3000 "--window-size=412,915" "--screenshot=$png" $url 2>$null | Out-Null
  Start-Sleep -Milliseconds 300
}
$n = (Get-ChildItem $out -Filter 'celular-*.png').Count
L "1. Capturas no tamanho de celular (412x915): $n arquivos"

# ---------- 2. Texto do Copiar e lembrar ----------
function TextoCopiar($q) {
  $dom = Join-Path $env:TEMP 'traduzida-android-dom.txt'
  Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom -ArgumentList `
    '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-dom`"", '--virtual-time-budget=4000', '--dump-dom', "`"$base$q`""
  $h = [IO.File]::ReadAllText($dom, [Text.Encoding]::UTF8)
  if ($h -match '(?s)<pre id="teste-copiar" hidden="">(.*?)</pre>') {
    return [uri]::UnescapeDataString($Matches[1])
  }
  return $null
}
$assin = "`n`n—`nBíblia Traduzida`nTraduzida do inglês (WEB, domínio público) com ajuda de IA`nProjeto aberto: https://github.com/RomuloCSR/biblia-traduzida-celular-android-apk`nDoação espontânea para a obra via PIX: 21980934118"
$jo = TextoCopiar '?copiar=1&cap=43-3&marcar=16'
$ok1 = $jo -and $jo.StartsWith("João 3:16`n`n[16] ") -and $jo.EndsWith("https://www.biblialivre.app.br/biblia-traduzida/joao/joao3.html$assin")
L "2a. Copiar João 3:16 marcado: $(if ($ok1) {'OK'} else {'FALHOU'})"
if ($jo) { [IO.File]::WriteAllText((Join-Path $out 'copiar-joao-3-16.txt'), $jo, (New-Object Text.UTF8Encoding $false)) }
$lc = TextoCopiar '?copiar=1&cap=42-17'
$ok2 = $lc -and $lc.Contains("[36] (sem texto neste versículo na fonte)") -and $lc.StartsWith("Lucas 17`n`n[1] ") -and $lc.EndsWith("lucas/lucas17.html$assin")
L "2b. Copiar Lucas 17 inteiro (com o 36 vazio): $(if ($ok2) {'OK'} else {'FALHOU'})"

$dom2 = Join-Path $env:TEMP 'traduzida-android-dom2.txt'
$lembrar = 'file:///' + ((Join-Path $PSScriptRoot 'teste-lembrar.html') -replace '\\', '/')
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom2 -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-lembrar`"", '--virtual-time-budget=6000', '--dump-dom', "`"$lembrar`""
$h2 = [IO.File]::ReadAllText($dom2)
L "2c. Lembrar o último capítulo (Gênesis 4, fecha e abre): $(if ($h2 -match 'LEMBROU_OK') {'OK'} else {'FALHOU'})"

# ---------- 3. A tela dentro do APK ----------
$apk = Join-Path $raiz 'release-1.1\BibliaTraduzida.apk'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z = [IO.Compression.ZipFile]::OpenRead($apk)
$dif = 0; $qtd = 0
foreach ($e in $z.Entries | Where-Object { $_.FullName -like 'assets/ui/*' }) {
  $qtd++
  $s = $e.Open(); $ms = New-Object IO.MemoryStream; $s.CopyTo($ms); $s.Dispose()
  $local = Join-Path $raiz ('ui\' + $e.FullName.Substring(10).Replace('/', '\'))
  if (-not (Test-Path $local) -or -not [Linq.Enumerable]::SequenceEqual([byte[]]$ms.ToArray(), [IO.File]::ReadAllBytes($local))) { $dif++; L "   DIFERENTE: $($e.FullName)" }
}
$z.Dispose()
L "3. APK: $qtd arquivos da tela, diferentes da pasta ui\: $dif"

# ---------- 4. Palavras proibidas ----------
# Textos do app (tudo menos o texto bíblico, que é copiado como está), README e RELEASE.md.
$proibidas = 'popular', 'pouca prática', 'criança', '(?<![-\w])child(ren)?\b', 'World English', 'youtube', 'adsense', 'publicidade', '[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[a-z]{2,}'
$arquivos = @(Get-ChildItem (Join-Path $raiz 'ui') -Recurse -File | Where-Object { $_.Name -ne 'biblia.js' -and $_.Extension -ne '.png' })
$arquivos += Get-ChildItem (Join-Path $raiz 'android\app\src') -Recurse -File -Include *.kt, *.xml
$arquivos += Get-ChildItem (Join-Path $raiz 'android\montar-apk.sh')
$arquivos += Get-ChildItem (Join-Path $raiz 'README.md') -ErrorAction SilentlyContinue
$arquivos += Get-ChildItem (Join-Path $raiz 'release-1.1\RELEASE.md') -ErrorAction SilentlyContinue
$achou = 0
foreach ($f in $arquivos) {
  $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  foreach ($p in $proibidas) {
    $m = [regex]::Matches($txt, $p, 'IgnoreCase')
    if ($m.Count) { $achou += $m.Count; L "   PROIBIDA '$p' x$($m.Count) em $($f.FullName)" }
  }
}
L "4. Palavras proibidas nos textos do app, README e RELEASE.md ($($arquivos.Count) arquivos): $achou"
# ---------- 5. Início pelo ícone e pelo título (1.1) ----------
$dom3 = Join-Path $env:TEMP 'traduzida-android-dom3.txt'
$inicio = 'file:///' + ((Join-Path $PSScriptRoot 'teste-inicio.html') -replace '\\', '/')
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom3 -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-inicio`"", '--virtual-time-budget=6000', '--dump-dom', "`"$inicio`""
$h3 = [IO.File]::ReadAllText($dom3)
$r5 = if ($h3 -match '<pre id="r">(.*?)</pre>') { $Matches[1] } else { 'sem resposta' }
$okGh = $r5 -match ('GITHUB=' + [regex]::Escape([uri]::EscapeDataString('https://github.com/RomuloCSR/biblia-traduzida-celular-android-apk')) + '(\s|$)')
foreach ($k in 'ROTULO', 'ICONE', 'TITULO', 'ABRIU', 'GN13') { L "5. $k`: $(if ($r5 -match "$k`_OK") {'OK'} else {'FALHOU'})" }
L "5. GitHub do app no Sobre: $(if ($okGh) {'OK'} else {'FALHOU'})"

[IO.File]::WriteAllText((Join-Path $out 'resultado-testes.txt'), ($log -join "`r`n"), (New-Object Text.UTF8Encoding $false))
