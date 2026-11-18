#Requires -Version 7.0
# Mede os PDFs com Poppler e Python padrao, sem bibliotecas adicionais.
param([string]$Python = 'python3')
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/contratos-ci.ps1"
$null = Confirmar-Python $Python
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $saida = 'build/f05'
    New-Item -ItemType Directory -Force -Path $saida | Out-Null
    foreach ($perfil in 'monografia', 'artigo') {
        $fonte = "\documentclass[perfil=$perfil]{undftex}`n\addbibresource{tests/tipografia.bib}`n\begin{document}\undfsumario\textual\input{tests/tipografia-conteudo}\printundfreferences\end{document}"
        Set-Content -LiteralPath "$saida/f05-$perfil.tex" -Value $fonte -Encoding utf8
    }
    # Insere a mesma prova no fluxo completo de cada wrapper, sem editar o modelo.
    foreach ($modelo in 'portfolio', 'relatorio-projeto', 'negocio-tecnologico') {
        $fonte = Get-Content -LiteralPath "$modelo.tex" -Raw -Encoding utf8
        $fonte = $fonte.Replace('\begin{document}', "\addbibresource{tests/tipografia.bib}`n\begin{document}")
        $fonte = $fonte.Replace('\printundfreferences', '\input{tests/tipografia-conteudo}\printundfreferences')
        Set-Content -LiteralPath "$saida/f05-$modelo.tex" -Value $fonte -Encoding utf8
    }
    foreach ($nome in 'monografia', 'artigo', 'portfolio', 'relatorio-projeto', 'negocio-tecnologico') {
        Compilar-Regressao "$saida/f05-$nome.tex" $saida
        & $Python tests/verificar-tipografia.py "$saida/f05-$nome.pdf" $nome
        if ($LASTEXITCODE -ne 0) { throw "Tipografia F05 reprovada: $nome" }
    }
    $global:LASTEXITCODE = 0
} finally { Pop-Location }
