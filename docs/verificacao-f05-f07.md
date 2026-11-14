# F05 e F07 — Contratos de apresentação e produtos

## F05

Os títulos primários usam 12 pt, conforme a tabela de normalização da Parte I.
O nível quinário conserva o itálico e passa a usar também o negrito previsto
na linha de demais seções do manual, tanto no corpo quanto no sumário.
As citações longas usam `footnotesize`, que corresponde a 10 pt na classe fixa
de 12 pt. Os tamanhos adequados do corpo, fontes de ilustração e notas foram
preservados. A família tipográfica institucional continua pendente de decisão.

O guia de uso chama o argumento de título de `undffigura` de legenda. Essa
terminologia e a linha de legendas/fontes do manual sustentam 10 pt nas captions
de figuras e tabelas. Trata-se da aplicação da política escrita do projeto.
As normas distinguem identificação, legenda explicativa e fonte, e essa escolha
de tamanho específico permanece institucional.

O `tocloft`, necessário às listas, redefinia os comandos `l@section` e seguintes
depois das definições do sumário. O carregamento de `titletoc` e `tocloft` agora
antecede as definições do sumário, preservando os comandos de listas do `tocloft`.
O sumário utiliza as mesmas ênfases dos títulos em ambos os perfis.
Isso segue a recomendação da NBR 6027:2012, 6.2. A NBR 6024 admite recursos
tipográficos para a hierarquia, sem impor uma família definitiva.

O filete de 5 cm e a continuação da nota alinhada sob a primeira letra do texto
atendem aos requisitos da NBR 14724:2024, 5.2.1. O expoente conserva destaque.
Os contadores e destinos das notas continuam sob os mecanismos existentes.

`scripts/verificar-tipografia.ps1` compila os dois perfis e versões de prova dos
wrappers de portfólio, relatório de projeto e negócio tecnológico. Usa Python
padrão e Poppler para verificar fontes e ênfases no PDF, distância entre
indicativos e títulos no sumário, posições de notas
multilinha/multiparágrafo, prefixos das listas, conteúdo e um raster a 144 dpi do filete. Os resultados
ficam em `build/f05/*-resultado.json`. Tamanhos extraídos em zoom 2 correspondem
a 24 px para 12 pt e 20 px para 10 pt, considerando o arredondamento do Poppler.
O filete admite até três pixels de tolerância de rasterização.

Títulos primários numerados usam o recuo pendente nativo `\@hangfrom`, que mede
o indicativo e seu espaço na fonte efetiva. As continuações ficam sob a primeira
letra do título, conforme NBR 14724:2024, 5.2.2, e NBR 6024:2012, 4.1 i.
A mesma prova F05 mede títulos de uma, duas e quatro ou mais linhas, capítulos
1, 10 e 100, acentos, palavras longas e pontuação nos quatro fluxos monográficos.
Inclui controle secundário multilinha, capítulo sem número, fonte/negrito,
centralização, contador preservado e correspondência entre AUX, sumário,
destinos PDF e links de `ref`/`pageref`. O perfil artigo conserva suas provas
existentes, pois usa seções como nível primário.
A geometria de palavras extraída por `pdftotext -bbox` admite 0,05 pt PDF.
Essa tolerância acomoda o arredondamento da extração de seis casas decimais e
permanece dez vezes menor que um pixel a 144 dpi. O oráculo reprova o mecanismo
anterior mesmo quando o compilador retorna zero.

## F07

A validação de nomes-base da mesma seleção permanece antecipada e ignora caixa.
Entre chamadas, `build/perfis/proveniencia.json` registra as origens relativas
normalizadas e os hashes de todos os arquivos da geração. Caminhos equivalentes
com `.` e `..` dentro do checkout identificam a mesma origem. Links de origem e
saída são recusados. A identidade de caminho respeita caixa em Linux e ignora
caixa em Windows. Os nomes-base conflitantes são sempre comparados sem caixa.

Uma recompilação da mesma origem pode atualizar seu produto. Uma origem distinta
com o mesmo nome-base é recusada antes de compilar ou tocar a geração pública.
Produtos antigos sem manifesto, arquivos acrescentados/alterados e manifestos
inconsistentes são recusados. Preserve essas saídas e use outro checkout limpo
para iniciar a proveniência. O mecanismo não atribui autoria a arquivos legados.

O processo mantém um bloqueio exclusivo de arquivo durante toda a operação.
A compilação ocorre em `build/perfis-etapa-UUID/`, com uma cópia dos produtos
aprovados que serão mantidos. Os produtos dos documentos selecionados precisam
ser gerados novamente. Compilação, leitores, verificadores bibliográficos e
`pdfinfo` devem passar antes da publicação local da geração. O manifesto é
gravado na etapa e conferido contra o conjunto real de arquivos.

A troca usa renames no mesmo volume, passando por `build/perfis-anterior`.
Uma falha de compilação mantém PDF, auxiliares, resumos e manifesto públicos
inalterados. O resumo de falha e os diagnósticos ficam fora da geração pública.
Uma falha de rename tenta restaurar a geração anterior. Se o processo for
interrompido entre renames, a próxima chamada válida recupera a reserva sob o
mesmo bloqueio. Uma reserva após a conclusão da troca é removida somente após
validar as duas gerações. Estados inválidos exigem inspeção e ficam preservados.

Há um intervalo entre renames em que leitores externos podem encontrar o caminho
público temporariamente ausente. O bloqueio coordena os verificadores de perfis.
Compiladores ou editores externos que escrevam diretamente em `build/perfis`
exigem coordenação própria. Falha física de disco/energia e atomicidade para
leitores alheios ao bloqueio ficam fora da garantia. F06 continua com seu próprio
contrato e diretórios isolados.

Os 20 testes de `scripts/verificar-colisoes-perfis.ps1` incluem chamadas reais,
PDFs e sentinelas, hashes/timestamps de toda a geração, recompilação da mesma
origem, caminhos equivalentes, caixa, nomes únicos, legado, produto alterado,
manifesto inválido, falha real, retorno zero sem produto, controles, bloqueio
entre processos, estados simulados de interrupção, origem em maiúsculas, nomes
prefixados e repetição do TCC oficial.
Os sete negativos originais e os demais 11 testes de infraestrutura permanecem.

## Executar

```powershell
pwsh -NoProfile -File scripts/verificar-tipografia.ps1 -Python python3
pwsh -NoProfile -File scripts/verificar-colisoes-perfis.ps1
```

Os dois verificadores integram o CI canônico. A regressão integral continua
exigindo checkout sem saídas anteriores. Os conjuntos bibliográficos permanecem
com 604 cenários, 22 suítes e 46 documentos, acrescidos dos testes específicos.
