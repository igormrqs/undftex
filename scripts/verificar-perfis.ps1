#Requires -Version 7.0
# Compila e le a selecao auditavel em tests/regressao.json, sem exigir Perl.
param([string[]]$Documentos)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/contratos-ci.ps1"
. "$PSScriptRoot/artefatos-perfis.ps1"
$contrato = Obter-ContratoRegressao
if (-not $PSBoundParameters.ContainsKey('Documentos')) { $Documentos = @($contrato.documentos) }
if ($Documentos.Count -eq 0 -or @($Documentos | Sort-Object -Unique).Count -ne $Documentos.Count) { throw 'Selecao de documentos vazia ou duplicada' }
Confirmar-NomesBaseUnicos (@($Documentos) + @($contrato.controles))
Push-Location (Split-Path $PSScriptRoot -Parent)
$compilados = @()
$suites = @()
$erroExecucao = $null
$transacao = $null
try {
    $Documentos = @($Documentos | ForEach-Object { Obter-OrigemPerfil $_ })
    $selecaoIntegral = $Documentos.Count -eq $contrato.documentos.Count -and -not (Compare-Object @($Documentos) @($contrato.documentos))
    $todos = @($Documentos) + @($contrato.controles)
    Confirmar-NomesBaseUnicos $todos
    $transacao = Iniciar-ArtefatosPerfis $todos
    $diretorio = $transacao.diretorio
    try {
        foreach ($documento in $Documentos) {
            Compilar-Regressao $documento $diretorio
            $compilados += $documento
        }
        $modelos = Get-Content -LiteralPath tests/avisos-biber.json -Raw -Encoding utf8 | ConvertFrom-Json
        foreach ($modelo in $modelos.PSObject.Properties.Name) {
            if ("tests/$modelo.tex" -in $Documentos) {
                & "$PSScriptRoot/verificar-modelo-biber.ps1" -Documento $modelo -Diretorio $diretorio
            }
        }
        foreach ($controle in $contrato.controles) {
            Compilar-Regressao $controle $diretorio -SemBibliografia
            $compilados += $controle
        }
        & "$PSScriptRoot/verificar-artigo.ps1" -Diretorio $diretorio -Documentos $Documentos
        & "$PSScriptRoot/verificar-relatorios.ps1" -Diretorio $diretorio -Documentos $Documentos
        if (@('tests/complementos-artigo.tex', 'tests/complementos-monografia.tex', 'tests/apud.tex', 'tests/objetos-extensos.tex', 'tests/inclusao-pdf.tex' | Where-Object { $_ -notin $Documentos }).Count -eq 0) {
            & "$PSScriptRoot/verificar-estrutura.ps1" -Diretorio $diretorio
        }
        foreach ($suite in $contrato.suites.PSObject.Properties) {
            $bibliografia = $suite.Name
            if ("tests/$bibliografia.tex" -in $Documentos) {
                $resultados = @()
                try {
                    & "$PSScriptRoot/verificar-bibliografia.ps1" -Diretorio $diretorio -Documento $bibliografia
                } finally {
                    $arquivo = "$diretorio/$bibliografia-resultados.json"
                    if (Test-Path -LiteralPath $arquivo) {
                        $resultados = @(Get-Content -LiteralPath $arquivo -Raw -Encoding utf8 | ConvertFrom-Json)
                        if ($resultados.Count -gt 0) {
                            $aprovados = @($resultados | Where-Object aprovado).Count
                            $suites += [pscustomobject]@{ nome = $bibliografia; avaliados = $resultados.Count; aprovados = $aprovados; reprovados = $resultados.Count - $aprovados }
                        }
                    }
                }
                if ($resultados.Count -ne $suite.Value) { throw "Contagem de resultados divergente: $bibliografia" }
            }
        }
    } catch {
        $erroExecucao = $_.Exception.Message
        throw
    } finally {
        $cenarios = [int](($suites | Measure-Object -Property avaliados -Sum).Sum)
        $aprovados = [int](($suites | Measure-Object -Property aprovados -Sum).Sum)
        $completa = $selecaoIntegral -and -not $erroExecucao
        $selecionadas = @($contrato.suites.PSObject.Properties.Name | Where-Object { "tests/$_.tex" -in $Documentos })
        $resumo = [pscustomobject]@{
            completa = $completa; documentos = $compilados; suites = $suites
            cenarios = $cenarios; aprovados = $aprovados; reprovados = $cenarios - $aprovados
            documentosNaoCompilados = @((@($Documentos) + @($contrato.controles)) | Where-Object { $_ -notin $compilados })
            suitesNaoAvaliadas = @($selecionadas | Where-Object { $_ -notin $suites.nome })
            erroExecucao = $erroExecucao
        }
        $arquivoResumo = if ($selecaoIntegral) { "$diretorio/resumo.json" } else { "$diretorio/resumo-parcial.json" }
        $resumoAnterior = if ($selecaoIntegral) { "$diretorio/resumo-parcial.json" } else { "$diretorio/resumo.json" }
        if (Test-Path -LiteralPath $resumoAnterior) { Remove-Item -LiteralPath $resumoAnterior }
        $resumo | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $arquivoResumo -Encoding utf8
        if ($completa) { Confirmar-ResultadoPerfis $resumo $contrato }
        if ($erroExecucao) {
            Copy-Item -LiteralPath $arquivoResumo -Destination build/perfis-falha.json -Force
            Write-Host "Diagnosticos preservados em $diretorio"
        }
        Write-Host "Perfis: integral=$completa; $($compilados.Count) documentos; $($suites.Count) suites avaliadas; $cenarios cenarios; $aprovados aprovados; $($cenarios - $aprovados) reprovados; erro de execucao=$([bool]$erroExecucao)."
    }
    Publicar-ArtefatosPerfis $transacao
} catch {
    if ($transacao) {
        $resumo.completa = $false
        $resumo.erroExecucao = $_.Exception.Message
        $resumo | Add-Member -NotePropertyName diretorioDiagnosticos -NotePropertyValue $diretorio -Force
        $resumo | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath build/perfis-falha.json -Encoding utf8
    }
    throw
} finally {
    if ($transacao) { $transacao.bloqueio.Dispose() }
    Pop-Location
}
