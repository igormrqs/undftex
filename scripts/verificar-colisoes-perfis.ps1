#Requires -Version 7.0
# F07 persistente: exercita a entrada real em uma copia isolada, inclusive falhas.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$raiz = Split-Path $PSScriptRoot -Parent
$temporario = Join-Path ([IO.Path]::GetTempPath()) ('undf-f07-' + [guid]::NewGuid().ToString('N'))
$temporario = [IO.Path]::GetFullPath($temporario)
$resultados = @()
New-Item -ItemType Directory -Path $temporario | Out-Null
try {
    $arquivos = @(& git -C $raiz -c core.quotepath=false ls-files --cached --others --exclude-standard)
    if ($LASTEXITCODE) { throw 'Nao foi possivel copiar fontes para F07' }
    foreach ($arquivo in $arquivos) {
        $destino = Join-Path $temporario $arquivo
        New-Item -ItemType Directory -Force -Path (Split-Path $destino) | Out-Null
        Copy-Item -LiteralPath (Join-Path $raiz $arquivo) -Destination $destino
    }
    foreach ($pasta in 'A', 'B') { New-Item -ItemType Directory -Path "$temporario/$pasta" | Out-Null }
    foreach ($item in @(@('A/caso', 'ORIGEM-A'), @('B/caso', 'ORIGEM-B'), @('B/CASO', 'ORIGEM-B'), @('B/caso-extra', 'ORIGEM-UNICA'))) {
        Set-Content -LiteralPath "$temporario/$($item[0]).tex" -Encoding utf8 -Value ("\documentclass{undftex}\begin{document}" + $item[1] + '.\end{document}')
    }
    function Estado-Publico {
        if (-not (Test-Path -LiteralPath "$temporario/build/perfis")) { return 'ausente' }
        return (@(Get-ChildItem -LiteralPath "$temporario/build/perfis" -Recurse -Force -File | Sort-Object FullName | ForEach-Object {
            "$($_.FullName)|$((Get-FileHash -LiteralPath $_.FullName).Hash)|$($_.LastWriteTimeUtc.Ticks)"
        }) -join "`n")
    }
    function Executar([string]$Id, [string]$Codigo, [string]$Erro = '', [switch]$CompiladorReal) {
        $antes = Estado-Publico
        $sentinela = "$temporario/compilador-chamado.txt"
        if (Test-Path -LiteralPath $sentinela) { Remove-Item -LiteralPath $sentinela }
        $prologo = ''
        if ($Erro -and -not $CompiladorReal) {
            $prologo = "function lualatex { Set-Content compilador-chamado.txt 'chamado'; throw 'Compilador nao deveria ser chamado' }`n"
        }
        $fonte = "`$ErrorActionPreference = 'Stop'`nSet-Location -LiteralPath `$PSScriptRoot`n$prologo`ntry {`n$Codigo`n} catch { [Console]::Error.WriteLine(`$_.Exception.Message); exit 1 }"
        Set-Content -LiteralPath "$temporario/probe.ps1" -Value $fonte -Encoding utf8
        $log = (& pwsh -NoProfile -File "$temporario/probe.ps1" 2>&1 | Out-String)
        $retorno = $LASTEXITCODE
        New-Item -ItemType Directory -Force -Path "$raiz/build/ci/f07" | Out-Null
        $log | Set-Content -LiteralPath "$raiz/build/ci/f07/$Id.txt" -Encoding utf8
        if ($Erro) {
            if ($retorno -eq 0 -or $log -notmatch $Erro) { throw "F07 $Id falhou por causa inesperada: $log" }
            $depois = Estado-Publico
            $antes | Set-Content -LiteralPath "$raiz/build/ci/f07/$Id-antes.txt" -Encoding utf8
            $depois | Set-Content -LiteralPath "$raiz/build/ci/f07/$Id-depois.txt" -Encoding utf8
            if ($depois -cne $antes) { throw "F07 $Id alterou produtos anteriores" }
            if (-not $CompiladorReal -and (Test-Path -LiteralPath $sentinela)) { throw "F07 $Id chamou compilador antes da rejeicao" }
        } elseif ($retorno -ne 0) { throw "F07 $Id nao compilou: $log" }
        $script:resultados += [pscustomobject]@{ id = $Id; aprovado = $true; exitCode = $retorno; erroEsperado = $Erro }
        Write-Host "F07 ${Id}: aprovado."
    }
    function Texto-Pdf([string]$Nome) {
        $texto = (& pdftotext -enc UTF-8 "$temporario/build/perfis/$Nome.pdf" - | Out-String)
        if ($LASTEXITCODE) { throw "PDF F07 ilegivel: $Nome" }
        return $texto
    }
    Executar 'P01-mesma-selecao' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex','B/caso.tex')" 'Nome-base conflitante:'
    Executar 'P02-primeira-origem' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')"
    if ((Texto-Pdf caso) -notmatch 'ORIGEM-A') { throw 'Sentinela A ausente' }
    Executar 'P03-chamadas-sucessivas' "./scripts/verificar-perfis.ps1 -Documentos @('B/caso.tex')" 'Nome-base conflitante com produto anterior:'
    Executar 'P04-caixa-entre-chamadas' "./scripts/verificar-perfis.ps1 -Documentos @('B/CASO.tex')" 'Nome-base conflitante com produto anterior:'
    $hashA = (Get-FileHash -LiteralPath "$temporario/build/perfis/caso.pdf").Hash
    (Get-Content -LiteralPath "$temporario/A/caso.tex" -Raw).Replace('ORIGEM-A', 'ORIGEM-A-RECOMPILADA') | Set-Content -LiteralPath "$temporario/A/caso.tex" -Encoding utf8
    Executar 'P05-recompilar-origem' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')"
    if ((Texto-Pdf caso) -notmatch 'ORIGEM-A-RECOMPILADA' -or (Get-FileHash -LiteralPath "$temporario/build/perfis/caso.pdf").Hash -eq $hashA) { throw 'Recompilacao da mesma origem nao atualizou o PDF' }
    Executar 'P06-caminho-equivalente' "./scripts/verificar-perfis.ps1 -Documentos @('./A/../A/caso.tex')"
    $hashA = (Get-FileHash -LiteralPath "$temporario/build/perfis/caso.pdf").Hash
    Executar 'P07-nome-unico-com-prefixo' "./scripts/verificar-perfis.ps1 -Documentos @('B/caso-extra.tex')"
    if ((Get-FileHash -LiteralPath "$temporario/build/perfis/caso.pdf").Hash -ne $hashA -or (Texto-Pdf caso-extra) -notmatch 'ORIGEM-UNICA') { throw 'Documento com nome unico perdeu produto anterior' }
    $manifesto = "$temporario/build/perfis/proveniencia.json"
    $original = Get-Content -LiteralPath $manifesto -Raw -Encoding utf8
    Remove-Item -LiteralPath $manifesto
    Executar 'P08-legado-sem-proveniencia' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')" 'Produtos sem proveniencia confiavel:'
    Set-Content -LiteralPath $manifesto -Value $original -Encoding utf8
    $pdfOriginal = [IO.File]::ReadAllBytes("$temporario/build/perfis/caso.pdf")
    [IO.File]::AppendAllText("$temporario/build/perfis/caso.pdf", 'ALTERADO')
    Executar 'P09-produto-alterado' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')" 'Produto alterado ou sem proveniencia confiavel:'
    [IO.File]::WriteAllBytes("$temporario/build/perfis/caso.pdf", $pdfOriginal)
    $fonteOriginal = Get-Content -LiteralPath "$temporario/A/caso.tex" -Raw -Encoding utf8
    Set-Content -LiteralPath "$temporario/A/caso.tex" -Value '\documentclass{undftex}\begin{document}\ComandoInexistenteFsete\end{document}' -Encoding utf8
    Executar 'P10-falha-preserva-pdf' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')" 'LuaLaTeX falhou:' -CompiladorReal
    Set-Content -LiteralPath "$temporario/A/caso.tex" -Value $fonteOriginal -Encoding utf8
    Set-Content -LiteralPath "$temporario/A/perfil-artigo.tex" -Value $fonteOriginal -Encoding utf8
    Executar 'P11-controle-automatico' "./scripts/verificar-perfis.ps1 -Documentos @('A/perfil-artigo.tex')" 'Nome-base conflitante:'
    # Outro processo tenta entrar enquanto este detem o mesmo bloqueio do ponto real.
    $bloqueio = [IO.File]::Open("$temporario/build/perfis.lock", 'OpenOrCreate', 'ReadWrite', 'None')
    try { Executar 'P12-processos-concorrentes' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')" 'Verificacao de perfis ocupada:' }
    finally { $bloqueio.Dispose() }
    # Injeta o estado de uma interrupcao entre os renames. A recuperacao devolve o lote.
    $antes = Estado-Publico
    [IO.Directory]::Move("$temporario/build/perfis", "$temporario/build/perfis-anterior")
    Set-Content -LiteralPath "$temporario/recuperar.ps1" -Value ". `$PSScriptRoot/scripts/artefatos-perfis.ps1`nSet-Location `$PSScriptRoot`ntry { `$t = Iniciar-ArtefatosPerfis @('A/caso.tex'); `$t.bloqueio.Dispose() } catch { throw }" -Encoding utf8
    & pwsh -NoProfile -File "$temporario/recuperar.ps1"
    if ($LASTEXITCODE -or (Estado-Publico) -cne $antes) { throw 'Recuperacao entre renames alterou o lote anterior' }
    $resultados += [pscustomobject]@{ id = 'P13-recuperar-interrupcao'; aprovado = $true; exitCode = 0 }
    Executar 'P14-oficial-primeira' "./scripts/verificar-perfis.ps1 -Documentos @('tcc.tex')"
    Executar 'P15-oficial-reexecucao' "./scripts/verificar-perfis.ps1 -Documentos @('./tcc.tex')"
    $semProduto = @'
function lualatex { $global:LASTEXITCODE = 0 }
./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')
'@
    Executar 'P16-zero-sem-produto-novo' $semProduto 'Saida obrigatoria ausente ou vazia:' -CompiladorReal
    $original = Get-Content -LiteralPath $manifesto -Raw -Encoding utf8
    Set-Content -LiteralPath $manifesto -Value '{invalido' -Encoding utf8
    Executar 'P17-manifesto-invalido' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')" 'Proveniencia invalida:'
    Set-Content -LiteralPath $manifesto -Value $original -Encoding utf8
    Set-Content -LiteralPath "$temporario/B/CAIXA.tex" -Value '\documentclass{undftex}\begin{document}ORIGEM-MAIUSCULA.\end{document}' -Encoding utf8
    Executar 'P18-origem-maiuscula' "./scripts/verificar-perfis.ps1 -Documentos @('B/CAIXA.tex')"
    if ((Texto-Pdf CAIXA) -notmatch 'ORIGEM-MAIUSCULA') { throw 'Origem em maiusculas nao preservada' }
    $antes = Estado-Publico
    Copy-Item -LiteralPath "$temporario/build/perfis" -Destination "$temporario/build/perfis-anterior" -Recurse
    & pwsh -NoProfile -File "$temporario/recuperar.ps1"
    if ($LASTEXITCODE -or (Estado-Publico) -cne $antes -or (Test-Path -LiteralPath "$temporario/build/perfis-anterior")) {
        throw 'Recuperacao apos troca concluida nao preservou a geracao publicada'
    }
    $resultados += [pscustomobject]@{ id = 'P19-reserva-apos-troca'; aprovado = $true; exitCode = 0 }
    $hashUnico = (Get-FileHash -LiteralPath "$temporario/build/perfis/caso-extra.pdf").Hash
    Executar 'P20-recompilar-sem-perder-prefixado' "./scripts/verificar-perfis.ps1 -Documentos @('A/caso.tex')"
    if ((Get-FileHash -LiteralPath "$temporario/build/perfis/caso-extra.pdf").Hash -ne $hashUnico) { throw 'Recompilacao perdeu o documento de nome prefixado' }
    if ((Texto-Pdf caso) -notmatch 'ORIGEM-A-RECOMPILADA') { throw 'PDF A nao foi preservado ao final' }
    if ($resultados.Count -ne 20) { throw 'Suite persistente F07 incompleta' }
    $resultados | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath "$raiz/build/ci/f07/resultados.json" -Encoding utf8
    Write-Host 'F07 persistente: 20 provas aprovadas.'
    $global:LASTEXITCODE = 0
} finally {
    $prefixo = [IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetTempPath()) 'undf-f07-'))
    if (-not $temporario.StartsWith($prefixo, [StringComparison]::OrdinalIgnoreCase)) { throw 'Limpeza F07 fora da copia descartavel' }
    Remove-Item -LiteralPath $temporario -Recurse -Force
}
