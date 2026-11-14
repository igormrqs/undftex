# Estabilização e preparação da integração

## Contratos de aceite

O fechamento técnico utiliza o CI canônico em Windows e Linux sobre o mesmo
conteúdo versionado. A execução Linux deve identificar o SHA da branch e
concluir os nove grupos de `scripts/verificar-ci.ps1`, com resumo completo,
604 cenários aprovados em 22 suítes e 46 documentos produzidos. Resultados de
commits anteriores servem como referência histórica.

| Frente | Contrato permanente | Evidência exigida |
|---|---|---|
| F01 | Nomes e metadados | 35 casos de `scripts/verificar-integridade.ps1` |
| F02 | Inclusões obrigatórias/opcionais e propagação de falhas | Controles positivos e negativos de `scripts/verificar-integridade.ps1` |
| F03 | Chamadas, referências, herança, datas, gêneros e casos especializados | 604 cenários e controles complementares da seleção central |
| F04 | Medição pré-textual, contadores, notas, AUX/BCF e apud | Sete resultados de `scripts/verificar-medicao.ps1` |
| F05 | Hierarquia, fontes, títulos multilinha, sumário, listas, citações, captions e notas | Cinco fluxos de `scripts/verificar-tipografia.ps1`, com geometria e raster |
| F06 | Preparação, validação e substituição recuperável dos PDFs de consulta | 33 testes do mecanismo externo do workspace |
| F07 | Nomes, proveniência, concorrência, preservação e recuperação | 20 provas persistentes, além dos sete negativos originais |

F06 pertence ao workspace e é validada separadamente. As verificações de
infraestrutura, auxiliares e as provas de F07 integram o nono grupo do CI.
As contagens sobrepostas identificam cobertura dentro desses grupos.
Os detalhes permanecem nos contratos de [CI](integracao-continua.md),
[medição F04](verificacao-medicao-f04.md) e
[tipografia e produtos F05/F07](verificacao-f05-f07.md).

## Fechamento editorial

Os três parágrafos com código inline da seção de citações e referências da
Parte II foram reescritos localmente. A sintaxe EDTF, os quatro campos de
títulos e o exemplo de `urldate` foram preservados. A verificação compara os
avisos e as páginas renderizadas da Parte II e do volume integrado.

Nas bases `obrigatorio/referencias.bib` e `exemplo/obrigatorio/referencias.bib`,
`brasil1996ldb` informa agora `date={1996-12-23}`, data da publicação original.
O título conserva a data do ato, 20 de dezembro de 1996. O cadastro oficial
confirma publicação no Diário Oficial da União, Seção 1, em 23/12/1996,
página inicial 27833. A data de acesso histórica foi preservada.
[Dados da norma na Câmara dos Deputados](https://www2.camara.leg.br/legin/fed/lei/1996/lei-9394-20-dezembro-1996-362578-norma-pl.html).

A fixture `tests/bibliografia-legislacao.bib` conserva o cadastro histórico
incompleto para testar o diagnóstico K02. Os drivers e os oráculos
bibliográficos preservam seus contratos. O aviso de identificação legal
literal solicita conferência humana do cabeçalho do ato.

## Pendências de dados e de homologação institucional

| Registro ou decisão | Pendência | Encaminhamento |
|---|---|---|
| `brasil1996ldb`, bases de uso | Fascículo do diário ainda ausente | Conferir o exemplar original antes de preencher `number`; esse campo identifica o fascículo |
| `latex-introducao` e `latexproject`, exemplos de artigo e relatórios | Data da página web ausente | Obter data identificada ou inferida com fundamento na fonte consultada |
| `ctan-biblatex`, exemplo de artigo | Data da página web ausente | Distinguir a data da página da data de uma versão do pacote |
| `strategyzer`, exemplo de negócio | Data da página web ausente | Conferir a página ou uma versão documental datada |
| Cadastros acadêmicos incompletos dos testes e corpus | Campos ausentes ou deliberadamente inválidos | Respeitar a origem e os contratos documentados em `tests/avisos-biber.json` e nos JSONs das suítes |
| Família tipográfica institucional | Escolha definitiva depende da instituição | Manter a configuração validada até decisão formal |
| Manuais e referências institucionais em minuta | Aprovação e obrigatoriedade dependem de ato competente | Preservar as qualificações de minuta e o escopo do curso |

As páginas consultadas de [LaTeX Project](https://www.latex-project.org/about/),
[CTAN](https://ctan.org/pkg/biblatex) e
[Strategyzer](https://www.strategyzer.com/library/the-business-model-canvas)
confirmam os recursos referenciados. A consulta atual não fundamenta uma data
de publicação para as versões historicamente citadas. A data de acesso e o
ano corrente não substituem essa informação. Os marcadores de data ausente
continuam visíveis até a revisão dos cadastros.

Essas pendências documentais e institucionais permitem o fechamento do código
nos contratos definidos. Cada trabalho preenchido exige revisão de suas
referências e das regras da unidade acadêmica antes da entrega.

## Operação e distribuição

`build/perfis` atende ao fluxo local de compilação e CI. Durante a troca entre
gerações, consumidores externos simultâneos podem observar indisponibilidade
temporária do diretório. O bloqueio coordena os verificadores cooperantes.
O procedimento oficial de consulta utiliza os PDFs distribuídos pelo mecanismo
F06 do workspace, com validação completa e autorização de substituição.

Antes da integração e distribuição, conferir

- Branch de trabalho versionada, árvore limpa e CI Linux aprovado no SHA final.
- Nove grupos e resumos completos, F06 validada separadamente em Windows.
- Diff e conflitos em relação à `main`, preservando o núcleo modular.
- Fontes, testes, fixtures, documentação, recursos e licenças previstos no
  [manifesto](../MANIFEST.md), com saídas geradas excluídas do histórico.
- Aprovação humana da integração e da disponibilização acadêmica, com as
  pendências institucionais registradas.
- Novo lote de PDFs compilado e validado por F06 antes da substituição autorizada.
- Revisão dos produtos de consulta e do índice antes de uma publicação oficial.

A integração à `main`, a atualização dos PDFs oficiais e a publicação de uma
release exigem autorização específica do responsável pelo projeto.
