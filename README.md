# BI LAB

Projeto integrador do 4º semestre de Ciência da Computação da **Faculdade Impacta**, nas disciplinas de Applied BI, Relational Database Programming (T-SQL) e Business Intelligence.

**Inteligência Eleitoral — Município de São Paulo · Eleições Gerais 2022**

O projeto transforma os dados abertos do TSE em indicadores sobre o perfil do eleitorado, o comparecimento, a abstenção e os resultados eleitorais. Ele foi construído a partir das 10 perguntas de negócio do [Termo de Abertura](docs/Termo_de_Abertura.pdf).

![Visão Geral do dashboard](docs/imagens/01_visao_geral.png)

**Equipe BI LAB:** Evellyn · Liandra · Isabella · Lucas Denobile · Maria Luiza 

---

## Arquitetura

```
Dados abertos do TSE (CSV) → SQL Server (staging) → Modelo dimensional (12 tabelas) → Power BI (Power Query + DAX)
```

| Etapa | O que foi feito | Onde está |
|---|---|---|
| Fontes | Bases de candidatos, votação por seção e comparecimento/abstenção do TSE (2022) | [Termo de Abertura](docs/Termo_de_Abertura.pdf) |
| Staging | Criação das tabelas, `BULK INSERT` dos CSVs tratados e consultas de conferência | [`sql/`](sql) |
| Consultas analíticas | JOIN, UNION ALL, funções de janela e CASE WHEN sobre o staging | [`sql/04_consultas_analiticas.sql`](sql/04_consultas_analiticas.sql) |
| Modelo dimensional | 2 tabelas fato e 10 dimensões em Star Schema | [`dados/modelo_dimensional/`](dados/modelo_dimensional) |
| Dashboard | Relatório Power BI com 5 páginas e medidas DAX | [`powerbi/BI_LAB.pbix`](powerbi/BI_LAB.pbix) |

## Modelo dimensional (Star Schema)

| Tabela fato | Grão | Linhas | Medidas |
|---|---|---|---|
| `fato_comparecimento` | turno × zona × gênero × faixa etária × escolaridade | 40.768 (base completa) | `qt_aptos`, `qt_comparecimento`, `qt_abstencao` e as colunas PcD, incluindo facultativo/obrigatório |
| `fato_votacao` | turno × cargo × zona × seção × votável | 59.366 (amostra de ~1%) | `qt_votos`, com `nr_votavel` como dimensão degenerada |

- **Dimensões compartilhadas:** `dim_turno` e `dim_zona`.
- **Dimensões de comparecimento:** `dim_genero`, `dim_faixa_etaria` e `dim_escolaridade`.
- **Dimensões de votação:** `dim_cargo`, `dim_partido`, `dim_candidato`, `dim_secao` e `dim_tipo_de_voto`.

São 12 relacionamentos 1:\*, todos ativos e com filtro em direção única, ligados pelas chaves substitutas `sk_*`.

## Perguntas de negócio e KPIs

| # | Pergunta | KPI | Base |
|---|---|---|---|
| P1 | Quais zonas tiveram maior abstenção e como variou entre os turnos? | 1 · Taxa de abstenção | Completa |
| P2 | Como variou a concentração no candidato mais votado a Governador? | 2 · Concentração de votos | Amostra |
| P3 | Qual a participação das pessoas com deficiência no eleitorado? | 3 · Representatividade PcD | Completa |
| P4 | Como o comparecimento PcD se compara ao geral? | 4 · Taxa de comparecimento | Completa |
| P5 | Como os partidos se comparam nos votos nominais para Dep. Federal? | 5 · Participação nominal | Amostra |
| P6 | Como o comparecimento feminino se compara ao masculino? | 4 · Taxa de comparecimento | Completa |
| P7 | Qual a proporção de votos de legenda por partido (Dep. Estadual)? | 6 · Força de legenda | Amostra |
| P8 | Quais faixas etárias têm maior participação no eleitorado? | 7 · Participação por faixa etária | Completa |
| P9 | Qual a proporção de brancos e nulos para Governador? | 8 · Brancos e nulos | Amostra |
| P10 | Qual nível de escolaridade predomina no eleitorado? | 9 · Participação por escolaridade | Completa |

Os indicadores marcados como **Amostra** vêm de uma amostra de ~1% da votação e aparecem no dashboard como estimativas.

## Principais resultados

| Indicador | 1º turno | 2º turno |
|---|---|---|
| Eleitorado apto | 9.314.190 | 9.314.190 |
| Comparecimento | 78,73% | 79,08% |
| Abstenção | 21,27% | 20,92% |
| Comparecimento PcD | 71,00% | 72,36% |
| Concentração Governador (estimativa) | 43,78% | 58,18% |
| Brancos e nulos Governador (estimativa) | 14,42% | 10,46% |

- A abstenção caiu em 54 das 58 zonas eleitorais entre os turnos.
- Faixa etária predominante: 40 a 44 anos (10,44%).
- Escolaridade predominante: ensino médio completo (28,65%).
- Para Deputado Federal, o PL teve a maior participação nos votos nominais (17,78%, estimativa).

## Dashboard

| Capa | Perfil do Eleitorado |
|---|---|
| ![Capa](docs/imagens/00_capa.png) | ![Perfil](docs/imagens/02_perfil_eleitorado.png) |
| **Resultados Eleitorais** | **Sobre os Dados** |
| ![Resultados](docs/imagens/03_resultados_eleitorais.png) | ![Sobre](docs/imagens/04_sobre_os_dados.png) |

## Como executar

1. **SQL Server (opcional).**
   - Coloque os CSVs tratados do TSE em `C:\Dados\`.
   - Rode os scripts de `sql/` em ordem, de `01` a `03`.
   - Depois, rode as consultas de `04_consultas_analiticas.sql`.
2. **Power BI.**
   - Abra `powerbi/BI_LAB.pbix` no Power BI Desktop.
   - O arquivo lê as planilhas de `C:\BI_LAB\tabelas\`, definido no parâmetro `PastaDados`. Para atualizar os dados, copie para essa pasta as 12 planilhas de `dados/modelo_dimensional/` e clique em **Atualizar**.
   - Para usar outra pasta, mude o caminho em **Transformar dados > Editar parâmetros > PastaDados**.

## Estrutura do repositório

```
├── dados/modelo_dimensional/   12 tabelas do Star Schema (.xlsx)
├── docs/
│   ├── Termo_de_Abertura.pdf
│   └── imagens/                capturas do dashboard
├── powerbi/BI_LAB.pbix         dashboard final
└── sql/                        scripts de staging e consultas analíticas
```

**Fonte dos dados:** Tribunal Superior Eleitoral, Portal de Dados Abertos (Eleições Gerais 2022).
