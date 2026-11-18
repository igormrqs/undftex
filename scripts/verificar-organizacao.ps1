#Requires -Version 7.0
# Confere links locais da documentacao contra o indice Git e impede o versionamento de saidas geradas.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$raiz = [IO.Path]::GetFullPath((Split-Path $PSScriptRoot -Parent))
$arquivos = @(& git -C $raiz -c core.quotepath=false ls-files)
if ($LASTEXITCODE -ne 0) { throw 'Execute em um checkout Git do UnDF-TeX.' }
$indiceGit = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
$diretoriosGit = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
foreach ($arq in $arquivos) {
    [void]$indiceGit.Add($arq)
    $partes = $arq -split '/'
    for ($i = 1; $i -lt $partes.Length; $i++) {
        [void]$diretoriosGit.Add(($partes[0..($i - 1)] -join '/'))
    }
}
$problemas = @()
$quantidadeLinks = 0
foreach ($arquivo in $arquivos) {
    if ($arquivo -match '(^|/)(build|node_modules|dist|_release)/|\.(aux|bcf|bbl|blg|log|toc|out|lof|lot|lofl|fls|fdb_latexmk|xdv|run\.xml|synctex\.gz)$') {
        $problemas += "Saida gerada versionada: $arquivo"
    }
    if ($arquivo.EndsWith('.pdf') -and $arquivo -notmatch '^(figuras|identidade|opcional|exemplo/opcional|manuais/.+/figuras)/') {
        $problemas += "PDF fora das pastas de recursos autorizadas: $arquivo"
    }
    if (-not $arquivo.EndsWith('.md')) { continue }
    $caminho = Join-Path $raiz $arquivo
    $conteudo = Get-Content -LiteralPath $caminho -Raw -Encoding utf8
    if ($conteudo -match '(?:\.\./)+(referencias|arquivo|Manual-ESETI|planejamento|temporario|documentos-restritos)(?:/|\b)') {
        $problemas += "Referencia a pasta externa ao repositorio em ${arquivo}"
    }
    $conteudoSemBlocos = [regex]::Replace($conteudo, '```[\s\S]*?```', '')
    $links = [regex]::Matches($conteudoSemBlocos, '\]\((?<destino><[^>]+>|[^)\s]+)(?:\s+"[^"\n]*")?\)')
    foreach ($link in $links) {
        $destino = $link.Groups['destino'].Value.Trim('<', '>')
        if ($destino -match '^[a-zA-Z][a-zA-Z0-9+.-]*:|^#') { continue }
        $destino = [Uri]::UnescapeDataString(($destino -split '#', 2)[0])
        if (-not $destino) { continue }
        $quantidadeLinks++
        $alvo = [IO.Path]::GetFullPath((Join-Path (Split-Path $caminho -Parent) $destino))
        $rel = [IO.Path]::GetRelativePath($raiz, $alvo).Replace('\', '/').TrimEnd('/')
        if ([IO.Path]::IsPathRooted($rel) -or $rel -eq '..' -or $rel.StartsWith('../')) {
            $problemas += "Link escapa da raiz do repositorio em ${arquivo}: $destino"
            continue
        }
        if ($rel -ne '.' -and -not $indiceGit.Contains($rel) -and -not $diretoriosGit.Contains($rel)) {
            $problemas += "Link local ausente ou com caixa divergente no Git em ${arquivo}: $destino"
        }
    }
}
if ($problemas.Count -gt 0) { throw ($problemas -join "`n") }
Write-Host "Organizacao verificada: $quantidadeLinks links locais conferidos no Git e ausencia de auxiliares versionados."
