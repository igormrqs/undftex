#Requires -Version 7.0
# Publicacao local de uma geracao completa. O bloqueio cobre preflight, build e troca.
function Obter-OrigemPerfil([string]$Documento) {
    $raiz = (Get-Location).ProviderPath
    $caminho = [IO.Path]::GetFullPath((Join-Path $raiz $Documento.Replace('\', '/')))
    $relativo = [IO.Path]::GetRelativePath($raiz, $caminho).Replace('\', '/')
    if ([IO.Path]::IsPathRooted($relativo) -or $relativo -eq '..' -or $relativo.StartsWith('../') -or
        [IO.Path]::GetExtension($relativo) -ne '.tex') { throw "Origem de perfil nao autorizada: $Documento" }
    $atual = $raiz
    foreach ($parte in ($relativo -split '/')) {
        $atual = Join-Path $atual $parte
        if ((Test-Path -LiteralPath $atual) -and
            ((Get-Item -LiteralPath $atual -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Link nao autorizado na origem: $Documento"
        }
    }
    if (-not (Test-Path -LiteralPath $caminho -PathType Leaf)) { throw "Fixture obrigatoria ausente: $Documento" }
    return $relativo
}

function Obter-InventarioPerfis([string]$Diretorio) {
    $Diretorio = [IO.Path]::GetFullPath($Diretorio)
    $arquivos = [hashtable]::new([StringComparer]::Ordinal)
    foreach ($item in (Get-ChildItem -LiteralPath $Diretorio -Recurse -Force)) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Link nao autorizado nos produtos: $($item.FullName)" }
        if ($item.PSIsContainer -or $item.FullName -eq (Join-Path $Diretorio 'proveniencia.json')) { continue }
        $relativo = [IO.Path]::GetRelativePath($Diretorio, $item.FullName).Replace('\', '/')
        $arquivos[$relativo] = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
    }
    return $arquivos
}

function Ler-ProvenienciaPerfis([string]$Diretorio) {
    $inventario = Obter-InventarioPerfis $Diretorio
    $arquivo = Join-Path $Diretorio 'proveniencia.json'
    if (-not (Test-Path -LiteralPath $arquivo -PathType Leaf)) {
        if ($inventario.Count) { throw "Produtos sem proveniencia confiavel: $Diretorio. Preserve a pasta e use um checkout limpo." }
        return @{ versao = 1; origens = [hashtable]::new([StringComparer]::OrdinalIgnoreCase); arquivos = @{} }
    }
    try { $estado = Get-Content -LiteralPath $arquivo -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable }
    catch { throw "Proveniencia invalida: $arquivo" }
    if ($estado.versao -ne 1 -or $estado.origens -isnot [Collections.IDictionary] -or
        $estado.arquivos -isnot [Collections.IDictionary] -or $estado.arquivos.Count -ne $inventario.Count) {
        throw "Proveniencia inconsistente: $arquivo"
    }
    foreach ($nome in $inventario.Keys) {
        if (-not $estado.arquivos.Contains($nome) -or $estado.arquivos[$nome] -cne $inventario[$nome]) {
            throw "Produto alterado ou sem proveniencia confiavel: $nome"
        }
    }
    $origens = [hashtable]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($nome in $estado.origens.Keys) {
        if ($origens.ContainsKey($nome)) { throw "Nomes-base duplicados na proveniencia: $nome" }
        $origens[$nome] = $estado.origens[$nome]
    }
    $estado.origens = $origens
    $pdfs = @($inventario.Keys | Where-Object { $_ -notmatch '/' -and $_ -match '\.pdf$' })
    foreach ($pdf in $pdfs) {
        $nome = [IO.Path]::GetFileNameWithoutExtension($pdf)
        if (-not $estado.origens.Contains($nome)) { throw "PDF sem origem registrada: $pdf" }
    }
    foreach ($nome in $estado.origens.Keys) {
        $correspondentes = @($pdfs | Where-Object { [StringComparer]::OrdinalIgnoreCase.Equals([IO.Path]::GetFileNameWithoutExtension($_), $nome) })
        if ($correspondentes.Count -ne 1) { throw "Origem sem PDF unico correspondente: $nome" }
    }
    return $estado
}

function Iniciar-ArtefatosPerfis([string[]]$Documentos) {
    $raiz = (Get-Location).ProviderPath
    $build = Join-Path $raiz 'build'
    foreach ($pasta in @($build, (Join-Path $build 'perfis'), (Join-Path $build 'perfis-anterior'), (Join-Path $build 'perfis.lock'))) {
        if ((Test-Path -LiteralPath $pasta) -and
            ((Get-Item -LiteralPath $pasta -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Link nao autorizado nos produtos: $pasta"
        }
    }
    New-Item -ItemType Directory -Force -Path $build | Out-Null
    try { $bloqueio = [IO.File]::Open((Join-Path $build 'perfis.lock'), 'OpenOrCreate', 'ReadWrite', 'None') }
    catch { throw 'Verificacao de perfis ocupada: outro processo detem build/perfis.lock' }
    try {
        $publico = Join-Path $build 'perfis'
        $reserva = Join-Path $build 'perfis-anterior'
        if ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($reserva)) -ne $build) { throw 'Reserva fora de build' }
        # Renames no mesmo volume. Recupera interrupcao entre as duas trocas.
        if (Test-Path -LiteralPath $reserva) {
            $null = Ler-ProvenienciaPerfis $reserva
            if (Test-Path -LiteralPath $publico) {
                $null = Ler-ProvenienciaPerfis $publico
                Remove-Item -LiteralPath $reserva -Recurse -Force
            } else { [IO.Directory]::Move($reserva, $publico) }
        }
        $estado = @{ versao = 1; origens = [hashtable]::new([StringComparer]::OrdinalIgnoreCase); arquivos = @{} }
        if (Test-Path -LiteralPath $publico) { $estado = Ler-ProvenienciaPerfis $publico }
        $comparador = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
        foreach ($documento in $Documentos) {
            $nome = [IO.Path]::GetFileNameWithoutExtension($documento)
            if ($estado.origens.Contains($nome) -and -not $comparador.Equals($estado.origens[$nome], $documento)) {
                throw "Nome-base conflitante com produto anterior: $($estado.origens[$nome]) e $documento ($nome)"
            }
        }
        $diretorio = 'build/perfis-etapa-' + [guid]::NewGuid().ToString('N')
        $etapa = Join-Path $raiz $diretorio
        New-Item -ItemType Directory -Path $etapa | Out-Null
        if (Test-Path -LiteralPath $publico) {
            Get-ChildItem -LiteralPath $publico -Force | Copy-Item -Destination $etapa -Recurse -Force
        }
        # Uma compilacao nova precisa produzir seus arquivos, sem aproveitar PDF/BCF antigo.
        foreach ($documento in $Documentos) {
            $nome = [IO.Path]::GetFileNameWithoutExtension($documento)
            $produtos = @('pdf', 'log', 'aux', 'bcf', 'bbl', 'blg', 'run.xml', 'toc', 'out', 'lof', 'lot', 'lofl') |
                ForEach-Object { "$nome.$_" }
            Get-ChildItem -LiteralPath $etapa -Force | Where-Object {
                $_.Name -in $produtos -or $_.Name -eq "datamodel-$nome"
            } | ForEach-Object {
                if ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($_.FullName)) -ne $etapa) { throw 'Produto fora da etapa' }
                Remove-Item -LiteralPath $_.FullName -Recurse -Force
            }
            $caminhoDoc = Join-Path $raiz $documento
            if (Test-Path -LiteralPath $caminhoDoc -PathType Leaf) {
                $fonteDoc = (Get-Content -LiteralPath $caminhoDoc -Raw -Encoding utf8) -replace '(?m)(?<!\\)((?:\\\\)*)%.*$', '$1'
                foreach ($inc in [regex]::Matches($fonteDoc, '\\(?:undfincludechapter|include)\s*\{([^{}]+)\}')) {
                    $relCap = $inc.Groups[1].Value.Trim('"').Replace('\', '/') -replace '\.tex$', ''
                    if ($relCap -and -not $relCap.StartsWith('/') -and '..' -notin ($relCap -split '/')) {
                        $auxCap = [IO.Path]::GetFullPath((Join-Path $etapa "$relCap.aux"))
                        if ($auxCap.StartsWith($etapa + [IO.Path]::DirectorySeparatorChar) -and (Test-Path -LiteralPath $auxCap -PathType Leaf)) {
                            Remove-Item -LiteralPath $auxCap -Force
                        }
                    }
                }
            }
        }
        return @{ bloqueio = $bloqueio; diretorio = $diretorio; etapa = $etapa; publico = $publico;
                  reserva = $reserva; origens = $estado.origens; documentos = $Documentos }
    } catch { $bloqueio.Dispose(); throw }
}

function Publicar-ArtefatosPerfis($Transacao) {
    $build = Join-Path (Get-Location).ProviderPath 'build'
    if ([IO.Path]::GetFullPath($Transacao.publico) -ne (Join-Path $build 'perfis') -or
        [IO.Path]::GetFullPath($Transacao.reserva) -ne (Join-Path $build 'perfis-anterior') -or
        [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Transacao.etapa)) -ne $build) { throw 'Transacao fora de build' }
    foreach ($documento in $Transacao.documentos) {
        $nome = [IO.Path]::GetFileNameWithoutExtension($documento)
        $pdf = Join-Path $Transacao.etapa "$nome.pdf"
        & pdfinfo $pdf > (Join-Path $Transacao.etapa "$nome-info.txt") 2>&1
        if ($LASTEXITCODE -ne 0) { throw "PDF de perfil invalido: $nome" }
        $Transacao.origens[$nome] = $documento
    }
    $estado = @{ versao = 1; origens = $Transacao.origens; arquivos = (Obter-InventarioPerfis $Transacao.etapa) }
    $estado | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $Transacao.etapa 'proveniencia.json') -Encoding utf8
    $null = Ler-ProvenienciaPerfis $Transacao.etapa
    if (Test-Path -LiteralPath $Transacao.publico) { [IO.Directory]::Move($Transacao.publico, $Transacao.reserva) }
    try { [IO.Directory]::Move($Transacao.etapa, $Transacao.publico) }
    catch {
        if (-not (Test-Path -LiteralPath $Transacao.publico) -and (Test-Path -LiteralPath $Transacao.reserva)) {
            [IO.Directory]::Move($Transacao.reserva, $Transacao.publico)
        }
        throw
    }
    if (Test-Path -LiteralPath $Transacao.reserva) { Remove-Item -LiteralPath $Transacao.reserva -Recurse -Force }
}
