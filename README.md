# Economia Aplicada e Dados Econômicos - Rio Grande do Sul

Projeto independente para ensino, pesquisa aplicada e divulgação de análises econômicas com dados públicos do RS.

## Como começar
1. Abra `Economia_Aplicada_Dados_RS.Rproj` no RStudio.
2. Abra `02_codigos/00_setup.R` e execute o script.
3. O script instala/carrega apenas os pacotes básicos e cria os diretórios de trabalho.
4. A instalação do pacote `dataRS` é feita separadamente, a partir do GitHub, após a auditoria de seu código e dependências.

## Fontes de referência
- DataRS: https://data.rs.gov.br/index.php
- API DataRS / IntegraRS: https://integra.ped.rs.gov.br/api-details#api=dee-dados-hml&operation=agregacao-geogrfica
- Pacote dataRS: https://github.com/fernandoilcruz/dataRS
- Invest RS / RS em Dados: https://investrs.org.br/rs-em-dados/
- RS em Dados: https://rsemdados.com.br/

## Organização
- `01_dados/raw`: arquivos originais, preservados sem alteração.
- `01_dados/interim`: dados intermediários.
- `01_dados/processed`: bases limpas e documentadas.
- `02_codigos`: scripts R.
- `03_notas_aula`: notas de aula em Quarto.
- `04_resultados`: tabelas, figuras e mapas.
- `05_artigos`: rascunhos e produtos de divulgação.
- `06_referencias`: dicionários, metadados e documentação das fontes.

Não coloque chaves de API, senhas ou dados protegidos no Git.
