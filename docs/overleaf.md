# Projeto-modelo no Overleaf

O modelo deve ser compartilhado por um link de **visualização**. Cada pessoa
cria sua própria cópia com **Copy Project**, preservando o projeto de referência.
Esse é um dos [fluxos recomendados pelo Overleaf para compartilhar modelos](https://docs.overleaf.com/templates/submitting-to-the-overleaf-template-gallery/alternatives-to-templates).

## Preparar e importar

Na raiz do repositório, com Git e PowerShell 7:

```powershell
pwsh -NoProfile -File ./scripts/preparar-overleaf.ps1
```

O pacote `build/overleaf/undftex-overleaf.zip` contém os 14 modelos e exemplos,
o núcleo compartilhado, conteúdos editáveis, imagens, licenças e instruções.
`ORIGEM.txt` identifica o commit de origem. A seleção usa o último commit
(`HEAD`); alterações locais ainda sem commit não entram no ZIP.
Manuais, testes, ferramentas de manutenção, arquivos de IA e saídas de
compilação ficam fora desse pacote de uso.

1. Acesse [seus projetos no Overleaf](https://www.overleaf.com/project).
2. Escolha **New Project > Upload Project** e envie o ZIP inteiro.
3. Nomeie o projeto como **UnDF-TeX — modelo para TCC**. Use a descrição ou o
   histórico do projeto para registrar o commit indicado em `ORIGEM.txt`.
4. Em **Settings > Compiler**, escolha **LuaLaTeX** e uma versão TeX Live
   compatível com o projeto. A compilação local não substitui essa conferência
   no ambiente do Overleaf.
5. Defina **Main document** como `tcc.tex` e recompile. A configuração
   `.latexmkrc` e os arquivos bibliográficos fazem parte do ZIP; o Biber é
   acionado pelo fluxo de compilação.

Mantenha o documento principal na raiz. Não envie a pasta do repositório como
uma pasta extra dentro do ZIP. Veja as orientações oficiais sobre
[importação de projetos](https://docs.overleaf.com/managing-projects-and-files/uploading-a-project),
[compilador e TeX Live](https://docs.overleaf.com/getting-started/recompiling-your-project/selecting-a-tex-live-version-and-latex-compiler)
e [documento principal](https://docs.overleaf.com/getting-started/recompiling-your-project/the-main-document).

## Escolher a modalidade

| Finalidade | Documento principal | Conteúdo para editar |
| --- | --- | --- |
| Monografia | `tcc.tex` | `capitulos/`, `obrigatorio/`, `opcional/` |
| Artigo autônomo | `artigo.tex` | `artigo/` |
| TCC em formato de artigo | `tcc-artigo.tex` | `artigo/` |
| Portfólio final | `portfolio.tex` | `modelos/portfolio/` |
| Registro parcial de projeto | `relatorio-projeto-aplicado.tex` | `modelos/projeto-aplicado/` |
| Projeto técnico/profissional | `relatorio-projeto.tex` | `modelos/relatorio-projeto/` |
| Negócio tecnológico | `negocio-tecnologico.tex` | `modelos/negocio-tecnologico/` |

Os exemplos preenchidos terminam em `-exemplo-undf.tex` e usam `exemplo/`.
Consulte o [índice dos modelos](../modelos/README.md) para os arquivos de cada
modalidade. Preserve `src/`, `undftex.cls`, `.latexmkrc` e os recursos
compartilhados ao editar o conteúdo do trabalho.

## Compartilhar para cópia

Depois de conferir a compilação no Overleaf, abra **Share**, ative
**Link sharing** e copie o **View Link**. Esse é o endereço a divulgar no
README. O link de edição deve ficar reservado à manutenção do projeto-modelo.

Quem receber o link deve abrir o projeto e escolher **Copy Project** para
criar uma cópia em sua conta. Essa cópia é independente; alterações posteriores
no modelo não atualizam automaticamente os trabalhos que já foram copiados.
Veja [compartilhamento](https://docs.overleaf.com/collaborating/sharing-a-project)
e [cópia de projetos](https://docs.overleaf.com/managing-projects-and-files/copying-a-project).

Para atualizar o modelo, gere outro pacote a partir do commit desejado,
atualize as fontes no projeto de referência, confira novamente o compilador,
o documento principal e a compilação, e registre o novo commit de origem.
