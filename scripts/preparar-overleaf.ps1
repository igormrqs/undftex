#Requires -Version 7.0
# Empacota somente as fontes versionadas de uso no Overleaf, a partir do HEAD.
param([string]$Destino)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot -Parent
if (-not $Destino) { $Destino = Join-Path $raiz 'build/overleaf/undftex-overleaf.zip' }
$Destino = [IO.Path]::GetFullPath($Destino)
if ([IO.Path]::GetExtension($Destino) -ne '.zip') { throw 'O destino deve ser um arquivo .zip.' }

$commit = & git -C $raiz rev-parse HEAD
if ($LASTEXITCODE -ne 0) { throw 'Execute no repositorio Git do UnDF-TeX.' }
$versionados = @(& git -C $raiz -c core.quotepath=false ls-tree -r --name-only HEAD)
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel listar as fontes versionadas.' }
$arquivos = @($versionados | Where-Object {
    $_ -match '^(src|modelos|exemplo|artigo|capitulos|obrigatorio|opcional|figuras|identidade)/' -or
    $_ -match '^[^/]+\.tex$' -or
    $_ -in @('.latexmkrc', 'undftex.cls', 'LICENSE', 'VERSION.txt', 'MANIFEST.md')
})
if ($arquivos.Count + 2 -gt 180) { throw 'O pacote excede 180 arquivos; reveja a selecao para upload no Overleaf.' }
$documentos = @($arquivos | Where-Object { $_ -match '^[^/]+\.tex$' -and $_ -ne 'LICENSE-LPPL-1.3c.tex' })
New-Item -ItemType Directory -Force -Path (Split-Path $Destino -Parent) | Out-Null
& git -C $raiz archive --format=zip "--output=$Destino" HEAD -- $arquivos
if ($LASTEXITCODE -ne 0) { throw 'Falha ao gerar o ZIP das fontes.' }

$leiaMe = @"
UnDF-TeX — modelo para Overleaf

1. Importe este ZIP em New Project > Upload Project, sem descompactar.
2. Configure o compilador como LuaLaTeX e escolha uma versão TeX Live compatível.
3. Defina tcc.tex como Main document para a monografia. A bibliografia usa Biber.
4. Para outra modalidade, selecione a entrada correspondente na raiz.

Entradas disponíveis (modelos em branco e exemplos preenchidos):
$($documentos -join "`n")

Edite capitulos/, obrigatorio/ e opcional/ para monografia; artigo/ para artigo;
modelos/ para relatórios e portfólio. exemplo/ contém demonstrações preenchidas.
src/ e identidade/ são compartilhados: preserve-os ao editar seu trabalho.

Para distribuir o modelo, mantenha o projeto original como base. Ative o link de
visualização em Share e publique somente esse link. Cada pessoa deve usar
Copy Project para trabalhar em sua própria cópia.

Este pacote contém as fontes de uso. Os manuais, testes e ferramentas de
manutenção permanecem no repositório completo, junto com a documentação:
https://github.com/igormrqs/undftex
https://github.com/igormrqs/undftex/blob/main/docs/overleaf.md

Licença: LPPL 1.3c ou posterior; consulte LICENSE e LICENSE-LPPL-1.3c.tex.
"@
$origem = "Repositorio: https://github.com/igormrqs/undftex`nCommit de origem: $commit`nFontes extraidas do HEAD, sem arquivos locais nao versionados.`n"
$zip = [IO.Compression.ZipFile]::Open($Destino, [IO.Compression.ZipArchiveMode]::Update)
try {
    foreach ($nota in @(@('LEIA-ME.txt', $leiaMe), @('ORIGEM.txt', $origem))) {
        $entrada = $zip.CreateEntry($nota[0])
        $entrada.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
        $escritor = [IO.StreamWriter]::new($entrada.Open(), [Text.UTF8Encoding]::new($false))
        try { $escritor.Write($nota[1].Replace("`r`n", "`n")) } finally { $escritor.Dispose() }
    }
} finally { $zip.Dispose() }
Write-Host "Pacote: $Destino"
Write-Host "Origem: $commit; arquivos: $($arquivos.Count + 2); documentos: $($documentos.Count)."
Get-FileHash -LiteralPath $Destino -Algorithm SHA256
