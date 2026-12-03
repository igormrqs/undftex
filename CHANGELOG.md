# Changelog

Todas as mudanças relevantes deste projeto devem ser registradas neste arquivo.

O formato segue uma adaptação simples do Keep a Changelog, em português.

## [Não lançado]

### Adicionado — preparação para Overleaf

- Gerador de ZIP de uso a partir das fontes do último commit, com os 14 modelos e exemplos, licenças, instruções e identificação de origem.
- Guia de importação, configuração e compartilhamento por link de visualização, com orientação de cópia e acesso pelo README.

### Corrigido — revisão 1.1.0 e integração à main

- Scripts com PowerShell 7, UTF-8 e validação de Python funcional; finais de linha e verificações de organização e infraestrutura explícitos.
- Hierarquia de seções, sumário, idioma brasileiro, âncoras, metadados e medição pré-textual revisados.
- Referências com alinhamento à esquerda, datas brasileiras, destaque de títulos, volumes, dados complementares e campos bibliográficos preservados; modelo de dados ampliado para os tipos suportados.
- Formatos específicos de títulos acadêmicos e relatórios preservam o destaque sem aspas herdadas; localização brasileira conserva a abreviação de preparação e os testes de volumes exigem `v.`.
- Estilos dos três manuais declaram seus próprios nomes com o caminho de carregamento; o integrado usa o pacote compartilhado, eliminando avisos de identidade sem afrouxar o CI.
- Citações `apud` preservam o vínculo com a obra consultada e aceitam localizadores textuais; busca de imagens considera os diretórios de `graphicspath`.
- Perfis e revisão incorporados à `main`, com orientação de download atualizada. A integração não altera a versão lançada nem publica novos PDFs.

### Corrigido — fechamento editorial da estabilização

- Três parágrafos da Parte II reformulados para acomodar código inline dentro da mancha, preservando exemplos EDTF, campos de títulos e data de acesso.
- Data de publicação original da LDB completada nas duas bases de uso com procedência na Câmara dos Deputados. A fixture histórica e os diagnósticos bibliográficos permanecem preservados.
- Contratos F01–F07, pendências bibliográficas e institucionais e procedimento de preparação da integração consolidados em `docs/estabilizacao.md`.

### Corrigido — F05 e F07 persistente

- Continuações de títulos primários numerados alinhadas à primeira letra por recuo pendente medido a partir do indicativo. A prova F05 verifica geometricamente títulos curtos e multilinha, números de um a três dígitos, controles secundários e sem número, sumário e destinos nos fluxos monográficos.
- Títulos primários de 12 pt, citações longas e captions de 10 pt, sumário com as ênfases do corpo e notas com filete de 5 cm e continuação alinhada. Cinco provas de PDF cobrem os dois perfis e os wrappers de relatórios.
- Proveniência persistente, bloqueio entre processos e compilação em staging protegem os produtos de perfis entre chamadas. Origens homônimas distintas e saídas legadas sem proveniência são recusadas. Falhas preservam a geração anterior, com recuperação de troca interrompida.
- Vinte provas adicionais F07 e o grupo F05 integram o CI, preservando os 604 cenários, 22 suítes, 46 documentos e os controles anteriores. Critérios e limites em `docs/verificacao-f05-f07.md`.

### Corrigido — F04

- A medição de conteúdo pré-textual restaura os contadores registrados pelo LaTeX, incluindo notas e destinos Hyperref, e não registra citações descartadas como impressas ou consultadas.
- Sete resultados de regressão específicos cobrem os dois perfis, os sete blocos medidos, notas e referências reais, entrada do TCC e preservação de avisos/bloqueio de tamanho; integrados ao CI sem alterar os 604 cenários, 22 suítes e 46 documentos existentes.
- Critérios normativos e limites documentados em `docs/verificacao-medicao-f04.md`; a revisão tipográfica F05 permanece separada.

### Corrigido — F07

- Nomes-base conflitantes na seleção de perfis e nos controles automáticos são recusados sem distinguir caixa, antes de compilar ou gravar resumos e produtos.
- O cadastro integral recebe a mesma validação; sete testes negativos verificam homônimos, diferenças de caixa, colisões com controles e preservação das saídas, mantendo os 604 cenários, 22 suítes e 46 documentos.

### Corrigido — diretorios auxiliares do CI

- Preparacao dos subdiretorios de auxiliares de capitulos antes do LuaLaTeX, incluindo inclusoes do exemplo e fontes geradas por F02, sem copiar fontes nem modificar modelos.
- Caminhos de saida limitados a build e inclusoes literais verificadas; doze controles de diretorios, auxiliares reais e rejeicoes integrados ao CI, preservando a regressao bibliografica e as onze injecoes existentes.

### Corrigido — F03-N

- Localizadores nativos `eid` de artigos são apresentados literalmente no bloco do periódico, sem prefixo de páginas nem conversão em número, DOI ou URL.
- Páginas e localizador coexistentes são preservados com orientação editorial; artigos sem `eid` mantêm a apresentação anterior.
- Vinte e nove casos permanentes incluem V14 original, zeros, códigos, páginas, DOI/URL/eprint, herança, letras, quatro apud e controles de outros gêneros; integrados à seleção central e à validação nativa existente.

### Integração contínua — F03-M

- Seleção única de 21 suítes/575 cenários e 45 documentos, com contagens de execução, saídas obrigatórias e indicação de validação parcial.
- F01/F02, nove controles herdados, corpus de onze bases, 32 casos da auditoria, dois mínimos, três manuais e testes negativos da infraestrutura integrados ao ponto de entrada local/CI.
- Avisos nativos de quatro suítes classificados por chave, conteúdo e multiplicidade; falha de Biber, aviso novo ou saída incompleta interrompem a execução.
- Ferramentas no mesmo contêiner TeX Live/Debian, diagnósticos preservados sem publicar PDFs oficiais. Homologação remota depende de execução posterior autorizada no GitHub.

### Corrigido — F03-L

- A presença de tradutor não bloqueia a derivação segura de shorttitle nem o diagnóstico de entrada pelo título. Os avisos usam a identidade fornecida pelo Biber, sem promover tradutor ou retirar a responsabilidade legítima de editor/organizador.
- Crédito nativo de tradução preservado nos drivers de livros, volumes, coletâneas, partes e artigos; títulos completos, opções de nomes, ordenação, letras e quatro apud permanecem nos contratos anteriores.
- Quarenta cenários permanentes incluem V01 literal, idiomas, TeX protegido, herança, títulos coincidentes, citações mistas e contagem de avisos. Não há alteração de schema ou ampliação geral do CI.


### Corrigido — F03-K3

- Referências de patentes preservam inventores no formato institucional, titular qualificado, título/subtítulo, identificador literal, âmbito, versão e eletrônicos. Notas de depósito, prioridade, publicação ou concessão mantêm seus papéis expressos; date/year identifica o documento consultado sem presumir situação jurídica.
- Quarenta cenários permanentes protegem V23, EV30/PI28, campos nativos, letras, refsections, títulos protegidos e quatro apud. Ausências e campos sem papel de patente recebem diagnóstico, sem completar dados nem criar campos novos.


### Corrigido — F03-K2

- Periódicos integrais entram pelo título, com local/editora e contrato explícito de coleção, parte de coleção e fascículo; preservam subtítulos, datas, volume/número, ISSN, editoria secundária e notas. Títulos TeX protegidos conservam sua caixa com diagnóstico.
- DOI exclusivo da coleção não é herdado por artigo ou fascículo; DOI próprio e via `xdata` permanece válido. Não há novo driver de artigo nem suporte novo a `eid`.
- Quarenta cenários permanentes conferem PDFs, links, avisos e os campos nativos de publicação autorizados no modelo de dados. A expectativa E214 foi corrigida para o novo contrato; seu cadastro permanece inalterado.

### Adicionado

- Regressão de integridade bibliográfica com 26 cenários de dados essenciais ausentes, aliases, referências completas pontuais, pontuação e controle de avisos indevidos.

- Matriz de ordenação com 14 cenários de nomes pessoais e institucionais, títulos, acentos, partículas, anos, letras, tipos documentais, ajustes explícitos e refsections independentes; o esquema `nyt` foi preservado.

- Regressão de autoria institucional e entrada pelo título com 25 cenários, incluindo siglas, hierarquias, abreviação, colisão de rótulos e os quatro apud sem autor.

- Regressão de obras recipientes com 18 cenários de subtítulos, conjuntos, volumes, aliases, `crossref`, `xdata` e identificadores próprios da parte.

- Regressão de responsabilidades bibliográficas com 20 cenários de autoria, editoria, organização, coordenação, compilação e autoria do recipiente.

- Regressão de referências eletrônicas com 39 cenários, conferência dos destinos de hiperlinks, caracteres e continuidade entre páginas, integrada ao fluxo local e de CI.

- Regressão permanente com 20 cenários de datas, 16 de desambiguação e 15 de apud, com leitura das chamadas e referências nos PDFs e integração local e de CI.

- Regressão bibliográfica com 23 casos de instituições, editora, local, aliases acadêmicos e campos ausentes, integrada aos verificadores local e de CI.

- Regressão de integridade para nomes de orientadores e inclusões obrigatórias/opcionais, com conferência do texto do PDF e de falhas esperadas de compilação.

- Campos GitHub e versão no relatório parcial, com orientação para repositório do projeto, README e evidências vinculadas a commit ou tag.
- Relatório final do portfólio de Projetos Aplicados, com modelo preenchível, exemplo independente, inventário completo e análise integradora do conjunto.
- Relatório parcial de cada projeto para preservar memória, conteúdo e evidências; exemplo com seis casos técnicos reproduzíveis e guia documental de um segundo projeto.

- Verificação da organização documental, dos links locais em Markdown e da ausência de auxiliares versionados, integrada ao GitHub Actions.
- Modelo final 1.4 de desenvolvimento e análise de negócio tecnológico, com exemplo didático independente e simulação financeira identificada.
- Exemplo preenchido do relatório final 1.3, índice de escolha dos modelos, arquivos editáveis separados por modalidade e conferência automática dos quatro PDFs.

### Corrigido

- AF03-07/eventos: contribuições e anais monográficos recebem composição própria, identidade pelo evento no todo e proteção de autoria/DOI da parte; 41 cenários permanentes, sem alterar periódicos integrais ou patentes.

- F03-J/AF03-06: jurisdição em maiúsculas apenas na referência legal; identificação literal do ato, fascículo/páginas do diário e edição independente preservados; 35 cenários e orientação de cadastro, sem inferir dados jurídicos.

- AF03-05: natureza acadêmica brasileira, datas explícitas de depósito/defesa independentes da edição citada, extensão e diagnósticos; regressão permanente com 36 cenários.

- Ordenação crescente de inteiros simples em títulos por chave `sorttitle` auxiliar, preservando `nyt`, títulos e rótulos; 32 cenários cobrem desambiguação, campos explícitos e limites que exigem revisão editorial.

- AF03-03: títulos protegidos e caixa mista preservados; rótulos ingleses
  dependem de idioma declarado. Regressão permanente com 23 cenários.


- AF03-08: notas materiais fornecidas em `note`, `addendum` e `pubstate`
  passam a ser preservadas nos drivers próprios, com deduplicação literal
  local e preservação dos impressores herdados. Regressão com 36 cenários,
  incluindo dez ocorrências reais de minuta e parte consultada, integrada
  aos verificadores local e de CI.

- AF03-02: subtítulos de periódicos são preservados nas referências de artigos,
  com separador condicional e distinção dos títulos/subtítulos do artigo.
  Regressão permanente com 15 cenários de pontuação, herança e preservação
  de campos e links, integrada aos verificadores local e de CI.

- AF03-01: capítulos sem autor deixam de usar o editor do recipiente na
  entrada, citação e ordenação; responsabilidades do livro e autoria
  cadastrada ou herdada legitimamente permanecem preservadas. Regressão
  permanente com 21 cenários integrada aos verificadores local e de CI.

- Separadores de artigos e trabalhos acadêmicos acompanham os campos impressos, eliminando `.,` nos casos verificados. Subtítulo sem título não se liga ao nome do autor por dois-pontos. Faltas essenciais recebem aviso com chave e campo, sem completar dados.
- Avisos de entrada pelo título verificam os nomes de origem antes da derivação de `labelname`, evitando falsos avisos em obras com autor; citações sem identidade disponível deixam de imprimir vírgula inicial solta.

- `organization` deixa de ser promovido automaticamente a autor. Entradas pelo título separam dados, apresentação e rótulo de citação, preservando a desambiguação nativa. Os quatro apud passam a identificar fontes sem autoria pelo título.

- Partes de monografias preservam títulos e subtítulos dos recipientes e conjuntos. Volumes informados são apresentados sem duplicação, e o DOI do livro não é herdado automaticamente pelo capítulo.

- Responsáveis editoriais principais passam a identificar sua função; autores e editores secundários são preservados em papéis distintos. Em partes de livros, `bookauthor` tem precedência autoral e o editor permanece como responsabilidade editorial.

- Drivers próprios preservam DOI, identificadores de repositório, suporte informado e os endereços de consulta; livros e coletâneas passam a imprimir URL e acesso fornecidos.
- DOI e URL de resolvedor literalmente iguais são apresentados uma vez; endereços distintos são preservados. Acesso incompleto recebe diagnóstico, e URLs longas podem quebrar sem perder caracteres ou invadir a margem.

- Datas passam a usar formatação nativa do BibLaTeX, preservando a precisão aplicável, intervalos e qualificadores informados; acesso e data original não substituem a publicação da edição citada. Publicação ausente gera aviso, sem inventar ano.
- Referências e os quatro comandos de apud preservam os sufixos das chamadas autor-data. Homônimos no mesmo ano são distinguidos por iniciais ou prenomes, mantendo o filtro de originais não consultadas.

- Campos de lista `institution` em trabalhos acadêmicos e `location` em legislação deixam de ser testados como campos simples.
- Relatórios preservam a instituição responsável, usam-na na imprenta quando não há editora e evitam repetir listas idênticas de instituição/editora no bloco de publicação.

- Remoção de titulações na folha de rosto passa a exigir delimitadores explícitos, preservando nomes iniciados por Ma, Me, Dr e outros prefixos semelhantes.
- Inclusão de capítulo inexistente passa a produzir erro com o caminho do arquivo, em vez de omitir conteúdo silenciosamente; arquivos opcionais preservam o contrato anterior.

### Alterado

- Publicação consolidada no repositório `undftex`, com base anterior na `main` e modelos atuais em `feature/perfis-tcc`; links dos manuais e guias atualizados para o repositório único.

- Roteiros parciais orientam piloto de síntese de até cinco páginas, com método, avaliação e evidências externas identificadas; portfólios distinguem a proposta de mínimo de três projetos ainda em revisão das regras aprovadas pelo curso.

- Entradas de Projeto Aplicado convertidas em registros parciais enxutos, sem apresentação de TCC; manual, índices e verificadores distinguem os registros do portfólio final.

- Roteiro de projeto técnico/profissional ampliado com vínculo, contribuição individual, evidências e balanço de execução; referência de agosto adotada sem exigir artigo.

- Guias de escolha e organização passam a indicar todas as modalidades e distinguem o caminho legado `opcional/` da obrigatoriedade dos dados catalográficos na entrega final.
- Índices de documentação e manuais acrescentados para separar uso, manutenção e registros históricos.
- Exemplos de compilação local passam a direcionar PDFs e auxiliares para `build/perfis/`.
- Protótipo de planejamento 1.3 convertido em relatório final de projeto técnico/profissional, com desenvolvimento realizado, entregas, resultados, avaliação, discussão e conclusão.
- Conteúdo anterior de `projeto-aplicado/` reorganizado em `modelos/relatorio-projeto/`; apresentação institucional compartilhada em `modelos/comum/`, preservando o perfil de monografia e os elementos obrigatórios/opcionais.

## [1.0.0] - 2026-10-20

### Adicionado

- Orientações para reaproveitar o TCC-artigo em submissão a revista, preservando a entrega acadêmica e adaptando o manuscrito às instruções editoriais.
- Protótipo de relatório de planejamento de projeto aplicado, com contexto, proposta, metodologia, entregáveis e cronograma, sem criar novo perfil nem alterar os elementos obrigatórios/opcionais do TCC.
- Entrega institucional preenchida em `tcc-artigo-exemplo-undf.tex`, com capa, folha de rosto e aprovação demonstrativa, compartilhando o conteúdo do artigo preenchido e integrada às verificações local e contínua.
- Artigo preenchido em `artigo-exemplo-undf.tex`, com conteúdo independente em `exemplo/artigo/`, resultados locais rastreáveis e demonstrações de citações, figura, tabela, equação e pseudocódigo; compilação incluída na verificação local e na integração contínua.
- Perfis `monografia` (padrão preservado) e `artigo` (experimental) na classe `undftex`.
- Modelos `artigo.tex` (autônomo) e `tcc-artigo.tex` (entrega institucional demonstrativa), com conteúdo compartilhado, resumo único e apresentação institucional condicionada ao curso.
- Identificação, vínculo e contato do autor em nota própria, título traduzido e abstract/keywords opcionais, e complementos pós-textuais em fluxo contínuo no perfil de artigo.
- Especificação consolidada da modalidade artigo, com adaptações institucionais explícitas e distinção entre monografia, TCC-artigo e manuscrito destinado a publicação.
- Verificações de resumo único, ausência de apresentação institucional no artigo autônomo, campos obrigatórios e limites inclusivos da faixa orientadora de 100–250 palavras.
- Pesquisa das características de TCC em formato de artigo, sem adotar SBC/REIC como base editorial, e guia de integração TeXstudio–GitHub.
- Verificação local dos perfis sem dependência de Perl e compilação do artigo e dos testes de numeração na integração contínua.

- Arquivo `.latexmkrc` para compilação em uma única chamada (`latexmk`), com LuaLaTeX + Biber, compatível com uso local e Overleaf.
- Workflow de integração contínua em `.github/workflows/build.yml` compilando o modelo em branco e o exemplo completo em ambiente limpo.
- Seção opcional de dados ou corpus após a metodologia, disponível no modelo em branco e demonstrada no exemplo completo.
- Manual acadêmico de TCC da UnDF em fonte LaTeX, separado do manual técnico do template.

### Corrigido

- Apêndices e anexos reiniciam seções e objetos com prefixo alfabético nos dois perfis, preservando sequências e destinos de hyperlinks distintos, inclusive nas referências por título.
- A bibliografia institucional omite obras originais usadas somente pelos comandos `apud` com duas chaves e as mantém quando citadas independentemente na mesma seção bibliográfica.
- Início de citações em bloco e pseudocódigos usa uma reserva de linhas, evitando que blocos curtos sejam antecipados por percentuais fixos da página; títulos extensos de pseudocódigo passam a quebrar na largura do texto.

- `.gitignore`: adicionadas as extensões `*.lofl` (lista de fluxogramas) e `texput.log`; removida a regra `*.lua`, que ocultaria código Lua legítimo; abertas exceções para PDFs que são fonte do trabalho em `figuras/`, `identidade/` e `opcional/` (ficha catalográfica, anexos e figuras vetoriais).
- Removidos artefatos de compilação órfãos espalhados em `capitulos/`, `exemplo/`, `obrigatorio/`, `opcional/` e `src/core/`.
- Glossário unificado em uma única implementação: o ambiente oficial `undfglossario` e o comando `\undfglossitem` passam a ser definidos em `abnt-nbr14724-2024.sty`, junto dos demais elementos pós-textuais; os nomes antigos `glossario`/`\glossariotermo` (implementação paralela não usada, com visual divergente) viram sinônimos de compatibilidade da mesma implementação, sem mudança visual para os modelos.
- `abnt-nbr10520-2023.sty` convertido em registro documental sem código executável: a interface manual legada de citações duplicava o fluxo oficial BibLaTeX/Biber e conflitava com o ambiente `citacaolonga` de `undf-biblatex.sty` caso fosse carregada manualmente. `abnt-nbr6024-2012.sty` recebeu o mesmo formato, apontando onde a numeração progressiva é implementada.

### Alterado

- Versão do UnDF-TeX alinhada em 1.0.0 no arquivo `VERSION.txt`, na identificação da classe e na documentação de compatibilidade.
- Versão editorial do manual completo e de suas partes alinhada em 1.0.0, com data de 20/10/2026 e links para o repositório público nos pontos de obtenção, documentação e manutenção.
- Referências do perfil de artigo passam a abrir em nova página com título centralizado, usando a mesma apresentação institucional do TCC convencional; a formatação das entradas continua compartilhada.
- Hierarquia visual de seções terciárias e quaternárias refinada para seguir diferenciação tipográfica progressiva.
- Fluxogramas agora possuem ambiente `undffluxograma`, fonte padronizada e exemplo com início/fim.
- Fluxogramas agora alternam automaticamente entre figura e lista própria quando passam de três ocorrências.
- Documentação revisada para refletir comandos atuais, política de imagens, BibLaTeX/Biber e decisões institucionais recentes.
- Comandos amigáveis em português para citações parentéticas, citações com autoria no texto e citações diretas curtas.
- Comandos oficiais de figura agora avisam na compilação quando imagens passam de `5 MB` e reforçam o aviso acima de `10 MB`, recomendando otimização para abaixo de `5 MB`.
- Pseudocódigo padronizado com rótulo e título acima do bloco, assinatura estilo Cormen alinhada à esquerda dentro do quadro, fonte abaixo e finalizadores locais como `Fim-se` e `Fim-para`.
- Figuras lado a lado agora são tratadas como figuras independentes, cada uma com legenda, rótulo, fonte e numeração próprios.
- Exemplo de errata atualizado para usar tabela no padrão visual da ABNT NBR 14724:2024.
- Paginação textual agora preserva a contagem iniciada na folha de rosto, sem contar o verso da folha de rosto com ficha catalográfica.
- Entradas de seções primárias no sumário agora acompanham a grafia em caixa alta usada no texto.
- Entradas de apêndices e anexos no sumário agora acompanham a grafia em caixa alta usada no texto.
- Entradas manuais do sumário agora recebem âncoras próprias para melhorar hyperlinks no PDF.
- Figuras agora exibem identificação acima da ilustração e fonte abaixo da ilustração.
- Logo da capa ampliada no bloco institucional.
- Documentação revisada para refletir versão registrada, validações, módulos carregados, política de imagens e padrão de commits.
- Modalidades de TCC reorganizadas, com a escolha da modalidade em seção própria e pôster tratado como forma de apresentação.
- Orientações ampliadas sobre ética, autorizações, proteção de dados, autenticidade da coleta, plágio, população, amostra e gestão de dados.
- Estrutura textual esclarecida conforme a ABNT NBR 14724:2024, incluindo alternativas para resultados e discussão e para o título da parte conclusiva.
- Terminologia pública revisada para tratar as divisões do TCC como seções, preservando os comandos e diretórios internos por compatibilidade.
- Obrigatoriedade de dados catalográficos, folha de aprovação, resumo em língua estrangeira e referências explicitada para a versão final.

## [0.1.0] - 2026-05-05

### Adicionado

- Documentação inicial do repositório para publicação no GitHub.
- Guia de uso em `docs/guia-de-uso.md`.
- Documento técnico de estrutura em `docs/estrutura-do-projeto.md`.
- Registro de decisões institucionais em `docs/decisoes-institucionais.md`.
- Arquivo `MANIFEST.md` para apoiar a identificação do trabalho sob LPPL.
- Arquivos de licenciamento LPPL.
- Exemplo completo com nota de rodapé, citação curta, citação longa, listas, figuras comparativas, fluxograma e pseudocódigo.
- Comando `\undffigurasladoalado` para comparação visual com duas imagens.
- Ambiente `undfpseudocodigo` para blocos de pseudocódigo com numeração de linhas.

### Alterado

- Organização do projeto para uso da classe pública `undftex`.
- Modelo em branco e exemplo completo alinhados à estrutura modular do template.
- Folha de aprovação ajustada para exibir banca no formato `Prof. Dr. Nome`, sem titulação em linha separada.
- Data de aprovação padronizada no modelo `Brasília, DF, dia de mês de ano`.
- Capa ajustada para não imprimir texto institucional quando a logo já estiver configurada.
- Validação de resumo e abstract passa a bloquear compilação quando o conteúdo parece ultrapassar uma página.
- Errata ajustada para evitar recuo de parágrafo no texto de correção.

### Observação

- PDFs compilados e arquivos auxiliares de LaTeX não devem ser versionados por padrão.
