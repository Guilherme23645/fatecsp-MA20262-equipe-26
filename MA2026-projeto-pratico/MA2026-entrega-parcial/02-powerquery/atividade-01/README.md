# Etapa 2 · Atividade 1 · Mobilidade Urbana

Equipe 26 — Preparar o ambiente e conectar às fontes (seções 2.1 a 2.4 do guia).

## 2.1 · Fontes conferidas

| Fonte | Caminho a partir de 02-powerquery |
| --- | --- |
| Planilhas anuais da SPTrans | dados_brutos/mobilidade/ |
| Totais anuais da SPTrans | dados_brutos/totais_anuais_sptrans.xlsx |
| Cadastros da Etapa 1 | ../01-excel/Mobilidade_01_Excel.xlsx |

A pasta de fontes anuais contém sptrans_2024.xlsx, sptrans_2025.xlsx e sptrans_2026.xlsx. Os cadastros Tab_Grupos e Tab_DePara foram conferidos no arquivo da Etapa 1.

## 2.2 · Parâmetros

No Excel para Windows com Power Query integrado (Microsoft 365 ou Excel 2021 ou posterior, conforme o guia), defina a localidade da pasta de trabalho como Português (Brasil). Para reproduzir a configuração de privacidade do guia com essas fontes locais, use as opções da pasta de trabalho atual.

Crie consultas nulas e cole o conteúdo de cada arquivo no Editor Avançado. Comece pelos parâmetros de texto obrigatórios do grupo 01_Parametros. Eles apontam para os arquivos locais deste clone. Em outro computador, ajuste seus valores para o caminho do clone correspondente.

1. pPastaMobilidade
2. pArquivoEtapa1
3. pArquivoTotaisAnuais

## 2.3 · Cadastros

Crie as consultas nesta ordem: cad_Etapa1, cad_DePara, dGrupo e cad_GrupoChave. Use 03_Cadastros para as consultas com prefixo cad_ e 05_Saida para dGrupo. Nesta atividade, use a opção Somente Criar Conexão.

## 2.4 · Pasta de dados brutos

Crie stg_Mobilidade_Bruto com o script desta pasta. A consulta lista arquivos .xlsx, exclui temporários iniciados por ~$ e mantém o conteúdo de cada arquivo como binário. A pré-visualização esperada mostra as três planilhas anuais. O arquivo de totais anuais está fora dessa pasta e tem parâmetro próprio.

Os scripts são o resultado desta atividade. Sua importação e conferência no Editor do Power Query continuam pendentes, pois o Excel 2013 disponível não expôs a interface de consultas. O arquivo de trabalho existente da equipe permanece na pasta principal de Power Query.
