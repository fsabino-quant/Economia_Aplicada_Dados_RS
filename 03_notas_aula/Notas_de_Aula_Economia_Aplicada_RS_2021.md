# Economia Aplicada e Dados Econômicos --- Rio Grande do Sul

## Notas de aula \| Diagnóstico municipal da estrutura produtiva --- 2021

# Apresentação

Estas notas documentam um exercício de economia aplicada com dados
municipais do Rio Grande do Sul. O objetivo é mostrar como organizar
dados econômicos, construir indicadores regionais, produzir mapas e
interpretar padrões territoriais com R.

O recorte empírico desta primeira versão é 2021, com cobertura dos 497
municípios gaúchos. Os resultados são exploratórios: descrevem a
estrutura produtiva municipal e não identificam, por si só, relações
causais.

## Objetivos de aprendizagem

-   Distinguir PIB e VAB.
-   Organizar e validar dados municipais.
-   Calcular participações setoriais e indicadores de concentração.
-   Interpretar o Quociente Locacional.
-   Calcular HHI e entropia de Shannon.
-   Integrar dados econômicos e malhas geográficas.
-   Construir mapas estáticos e interativos em R.
-   Reconhecer limites de interpretação e comparabilidade.

# 1. Dados e infraestrutura

## 1.1 Fonte principal

Utilizamos o pacote dataRS para consultar indicadores disponibilizados
para os municípios do Rio Grande do Sul. O catálogo consultado contém
milhares de variáveis e metadados sobre fontes e unidades. Foram
priorizados temas como Contabilidade Social, Agricultura, Emprego,
Finanças Públicas, Instituições Financeiras, Comércio, Exportações,
Demografia e Inovação.

Para 2021, foram selecionados PIB municipal, PIB per capita, VAB total e
VAB da agropecuária, indústria e serviços. A malha municipal foi obtida
com geobr, usando a divisão municipal de 2020. Os códigos municipais do
IBGE permitiram integrar dados e geometrias.

## 1.2 Organização do projeto

  Diretório              Conteúdo
  ---------------------- -----------------------------------
  01_dados/raw/          Dados brutos e arquivos originais
  01_dados/processed/    Bases tratadas e indicadores
  02_codigos/            Scripts R reproduzíveis
  03_notas_aula/         Notas, documentação e resultados
  05_produtos/figuras/   Mapas e gráficos
  06_referencias/        Catálogos, metadados e tabelas

Os scripts usam here::here() para construir caminhos relativos ao
projeto, reduzindo a dependência do diretório de trabalho manual.

## 1.3 Validação e cobertura

A base contém 497 municípios, com códigos municipais únicos. A
integração entre dados e malha foi validada, sem municípios sem
correspondência. O PIB total estava disponível até 2023, mas os
componentes setoriais do VAB utilizados nesta análise estavam
disponíveis até 2021. Adotou-se 2021 como ano comum.

# 2. PIB e VAB

O PIB mede o valor dos bens e serviços finais produzidos em um
território durante um período. Pela ótica da produção, pode ser
relacionado ao VAB dos setores mais os impostos líquidos de subsídios
sobre produtos.

O VAB mede o valor adicionado ao processo produtivo: valor da produção
menos consumo intermediário. É útil para analisar a composição setorial.

\[VAB municipal = VAB agropecuário + VAB industrial + VAB de serviços.\]

A soma dos três componentes apresentou diferenças residuais em relação
ao VAB total, compatíveis com arredondamentos.

## 2.1 Estrutura setorial agregada

  Setor          Participação na soma dos VABs municipais
  -------------- ------------------------------------------
  Agropecuária   14,9%
  Indústria      24,1%
  Serviços       60,9%

Essas participações foram calculadas sobre a soma dos VABs municipais
disponíveis. É necessário confrontá-las com os totais estaduais oficiais
antes de tratá-las como reprodução exata dos agregados do RS.

## 2.2 Concentração territorial do PIB

  Medida                           Resultado
  -------------------------------- -----------
  Maior município                  14,0%
  5 maiores                        27,8%
  10 maiores                       37,2%
  20 maiores                       49,1%
  50 maiores                       66,0%
  HHI municipal (0--10.000)        299,39
  Gini da distribuição municipal   0,748

O Gini mede desigualdade na distribuição territorial do PIB entre
municípios, não desigualdade de renda entre pessoas. O HHI aplicado a
municípios não deve ser interpretado automaticamente com limiares usados
em análises de concentração de mercado entre empresas.

# 3. Estrutura produtiva municipal

A participação do setor i no município j é s_ij = VAB_ij / VAB_j. O
setor predominante é aquele com maior participação no VAB local.

  Setor predominante   Municípios   Participação
  -------------------- ------------ --------------
  Serviços             246          49,5%
  Agropecuária         214          43,1%
  Indústria            37           7,4%

Predominância não significa exclusividade: os demais setores continuam
fazendo parte da economia municipal.

# 4. Quociente Locacional e especialização relativa

## 4.1 Conceito

O QL compara a participação de um setor na economia municipal com a
participação desse mesmo setor na economia de referência.

\[QL_ij = (VAB_ij / VAB_j) / (VAB_i,RS / VAB_RS)\]

Exemplo: se a agropecuária representa 30% do VAB municipal e 15% da
referência estadual, QL = 0,30 / 0,15 = 2. A participação local é duas
vezes a participação da referência.

## 4.2 Interpretação

  QL            Interpretação
  ------------- ----------------------------------------------------
  Menor que 1   Participação local inferior à referência
  Igual a 1     Mesma participação relativa
  Maior que 1   Especialização relativa
  Maior que 2   Participação local superior ao dobro da referência

O limite 2 é uma convenção descritiva adotada no exercício, não uma
fronteira universal. QL não mede diretamente produtividade,
competitividade, eficiência, qualidade do emprego ou volume absoluto.

## 4.3 Resultados exploratórios de 2021

  Setor          Municípios com QL \> 1   Municípios com QL \> 2
  -------------- ------------------------ ------------------------
  Agropecuária   397                      333
  Indústria      111                      29
  Serviços       75                       0

Entre os maiores QLs aparecem Jari, Pedras Altas e Maçambará na
agropecuária; Candiota, Aratiba e Triunfo na indústria; Porto Alegre,
Imbé e Arroio do Sal em serviços. Os rankings representam especialização
relativa, não tamanho econômico.

## 4.4 Referência estadual

Na execução inicial, a referência estadual foi aproximada pela soma dos
VABs municipais disponíveis. É necessário confrontá-la com os totais
estaduais oficiais e com a metodologia da fonte antes de apresentar o QL
como indicador definitivo baseado no agregado oficial.

# 5. Concentração e diversificação produtiva

A diversificação foi analisada inicialmente com três grandes setores. As
participações foram recalculadas usando a soma dos três componentes como
denominador, de modo que somassem 1.

## 5.1 Índice Herfindahl-Hirschman (HHI)

\[HHI_j = soma_i (s_ij)\^2\]

Com três setores, o HHI varia de 1/3 (participações iguais) a 1
(atividade concentrada em um setor). Quanto maior, maior a concentração.

## 5.2 Entropia de Shannon

\[H_j = - soma_i \[s_ij × ln(s_ij)\]\]

\[H normalizada_j = H_j / ln(3)\]

A entropia normalizada varia de 0 a 1. Próximo de 0 indica concentração;
próximo de 1 indica participações mais equilibradas entre os três
setores.

## 5.3 Número efetivo de setores

\[N efetivo_j = exp(H_j)\]

É uma tradução intuitiva da entropia: quantos setores com participações
iguais produziriam a mesma entropia observada. Com três setores, varia
de 1 a 3.

## 5.4 Resultados

  Indicador                              Média municipal
  -------------------------------------- -----------------
  HHI                                    0,479
  Entropia normalizada                   0,767
  Número efetivo de setores (entropia)   2,34

A distribuição da entropia concentrou-se principalmente entre 0,7 e 0,9.
Entre os municípios com maior entropia apareceram Westfália, Alto Feliz
e São José do Inhacorá. Entre os mais concentrados apareceram Porto
Alegre, Imbé, Arroio do Sal, Tramandaí e Candiota.

Porto Alegre ilustra a concentração em serviços: o popup apresentou
aproximadamente 0,1% de agropecuária, 9,5% de indústria e 90,5% de
serviços; HHI de 0,827; entropia normalizada de 0,29; e 1,37 setores
efetivos.

## 5.5 Relação entre HHI e entropia

A relação negativa observada é esperada porque ambos os indicadores são
calculados a partir das mesmas participações. A reta ajustada é
descritiva, não evidência de causalidade.

## 5.6 Limitação da agregação em três setores

Os indicadores medem diversificação entre três grandes setores, não
diversidade de atividades, complexidade econômica, inovação ou
resiliência produtiva. Um setor pode ser internamente concentrado em
poucas atividades.

# 6. Cartografia econômica e mapas interativos

A malha municipal foi integrada pelo código IBGE e transformada para
EPSG:4326. A validação indicou 497 municípios integrados, sem valores
ausentes nos indicadores cartografados.

Foram produzidos mapas do setor predominante, mapas de QL por setor,
mapa comparativo e mapa interativo da entropia. No mapa de QL, a escala
foi centrada em QL = 1 e transformada em log2, tornando comparáveis
valores como 0,5 e 2.

No mapa interativo, o usuário passa o mouse para ver o município e clica
para consultar VAB total, participações setoriais, setor predominante,
HHI, entropia e número efetivo de setores. O mapa utiliza tiles do Esri
WorldStreetMap; a camada de fundo depende de internet e da
disponibilidade do serviço.

## 6.1 Comunicação para público não especializado

-   Especialização relativa: o setor tem peso proporcionalmente maior no
    município do que na referência.
-   Diversificação: a produção está distribuída de maneira mais
    equilibrada entre os setores considerados.
-   Concentração: uma parcela maior do VAB está associada a um dos
    setores.

Não se deve afirmar que um município mais diversificado é
necessariamente mais desenvolvido, produtivo ou inovador. Essas
dimensões exigem indicadores adicionais.

# 7. Reprodutibilidade

  Script                                Finalidade
  ------------------------------------- -----------------------------
  00_setup.R                            Configuração inicial
  01_inventario_fontes.R                Inventário de fontes
  15_mapa_estrutura_produtiva.R         Mapa da estrutura produtiva
  16_quociente_locacional.R             Cálculo do QL
  17_mapas_quociente_locacional.R       Mapas de especialização
  18_diversificacao_produtiva.R         HHI, entropia e rankings
  19_mapa_interativo_diversificacao.R   Mapa interativo

As bases principais incluem PIB e VAB municipal de 2021, QL municipal,
indicadores de diversificação e o HTML do mapa interativo. Os arquivos
RDS preservam objetos R; os CSV facilitam inspeção e intercâmbio.

# 8. Limitações e próximos passos

1.  A análise setorial completa utiliza 2021; não representa uma
    fotografia atualizada.
2.  Os indicadores de diversificação usam apenas três grandes setores.
3.  A referência estadual do QL precisa ser validada contra os agregados
    oficiais.
4.  Mudanças de classificação, metodologia e cobertura podem afetar
    comparações temporais.
5.  QL, HHI e entropia são indicadores descritivos; não demonstram
    causalidade.
6.  Diversificação não equivale automaticamente a produtividade, renda,
    inovação ou bem-estar.

Próximos passos: validar agregados estaduais; explorar atividades mais
desagregadas; incorporar emprego, remuneração e produtividade; estudar
evolução temporal quando houver séries comparáveis; investigar relações
entre estrutura produtiva, crédito e investimento; e avaliar estratégias
de identificação antes de conclusões causais.

# 9. Perguntas para discussão em aula

1.  Por que um município pode ter QL elevado em um setor e, ainda assim,
    apresentar pequeno VAB absoluto?
2.  Qual é a diferença entre especialização relativa e diversificação?
3.  Por que HHI e entropia tendem a apresentar relação negativa?
4.  Um município com entropia elevada é necessariamente mais
    desenvolvido? Que informações adicionais seriam necessárias?
5.  Que problemas podem surgir ao comparar indicadores municipais ao
    longo do tempo?
6.  Como a disponibilidade de crédito poderia afetar a estrutura
    produtiva? E como a estrutura produtiva poderia afetar a demanda por
    crédito?
7.  Que estratégia empírica seria necessária para investigar causalmente
    essas relações?

Síntese: o exercício mostra como transformar dados públicos municipais
em indicadores e visualizações úteis para a análise regional. O
principal resultado não é um ranking isolado, mas a construção de uma
infraestrutura reproduzível para formular perguntas econômicas, testar
hipóteses e avançar para análises mais detalhadas.
