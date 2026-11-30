-- Enriquecimento de Dados & Desempenho Partidário (JOIN)
SELECT 
    v.CD_MUNICIPIO,
    v.NM_MUNICIPIO,
    v.NR_ZONA,
    c.NM_URNA_CANDIDATO,
    c.SG_PARTIDO,
    SUM(v.QT_VOTOS) AS Total_Votos_Nominais
FROM 
    dbo.Staging_Votacao v
INNER JOIN 
    dbo.Fonte_Candidatos_Bruta c 
    ON v.SQ_CANDIDATO = c.SQ_CANDIDATO AND v.NR_TURNO = c.NR_TURNO
WHERE 
    v.DS_CARGO = 'DEPUTADO FEDERAL'
GROUP BY 
    v.CD_MUNICIPIO, v.NM_MUNICIPIO, v.NR_ZONA, c.NM_URNA_CANDIDATO, c.SG_PARTIDO;

--2 Consolidação Temporal & Votos Nulos/Brancos (UNION ALL)
SELECT 
    1 AS NR_TURNO,
    NM_MUNICIPIO,
    NM_VOTAVEL,
    SUM(QT_VOTOS) AS Votos_Invalidos
FROM dbo.Staging_Votacao -- (ou tabela específica do Turno 1)
WHERE NM_VOTAVEL IN ('VOTO BRANCO', 'VOTO NULO') AND DS_CARGO = 'GOVERNADOR' AND NR_TURNO = 1
GROUP BY NM_MUNICIPIO, NM_VOTAVEL

UNION ALL

SELECT 
    2 AS NR_TURNO,
    NM_MUNICIPIO,
    NM_VOTAVEL,
    SUM(QT_VOTOS) AS Votos_Invalidos
FROM dbo.Staging_Votacao -- (ou tabela específica do Turno 2)
WHERE NM_VOTAVEL IN ('VOTO BRANCO', 'VOTO NULO') AND DS_CARGO = 'GOVERNADOR' AND NR_TURNO = 2
GROUP BY NM_MUNICIPIO, NM_VOTAVEL;

--3 Métricas Relativas & Concentração de Voto (Window Functions)

WITH CTE_Governador AS (
    SELECT 
        NR_TURNO,
        NM_MUNICIPIO,
        NM_VOTAVEL AS Candidato,
        SUM(QT_VOTOS) AS Votos_Validos_Candidato
    FROM dbo.Staging_Votacao
    WHERE DS_CARGO = 'GOVERNADOR' 
      AND NM_VOTAVEL NOT IN ('VOTO BRANCO', 'VOTO NULO')
    GROUP BY NR_TURNO, NM_MUNICIPIO, NM_VOTAVEL
)
SELECT 
    NR_TURNO,
    NM_MUNICIPIO,
    Candidato,
    Votos_Validos_Candidato,
    -- O PARTITION BY isola o total considerando Turno e Município juntos
    SUM(Votos_Validos_Candidato) OVER(PARTITION BY NR_TURNO, NM_MUNICIPIO) AS Total_Votos_Municipio_Turno,
    
    ROUND(CAST(Votos_Validos_Candidato AS FLOAT) / 
          NULLIF(SUM(Votos_Validos_Candidato) OVER(PARTITION BY NR_TURNO, NM_MUNICIPIO), 0) * 100, 2) AS Percentual_Concentracao_Voto,
          
    -- O ranking calcula a posição corretamente dentro de cada turno
    RANK() OVER (PARTITION BY NR_TURNO, NM_MUNICIPIO ORDER BY Votos_Validos_Candidato DESC) AS Posicao_Ranking
FROM 
    CTE_Governador;

--4 Regras de Negócio & Segmentação Demográfica (CASE WHEN)

SELECT 
    CD_MUNICIPIO,
    DS_FAIXA_ETARIA,
    QT_APTOS,
    CASE 
        WHEN DS_FAIXA_ETARIA IN ('16 anos', '17 anos', '18 a 20 anos', '21 a 24 anos') THEN 'Público Jovem (Foco Digital/Primeiro Voto)'
        WHEN DS_FAIXA_ETARIA IN ('25 a 29 anos', '30 a 34 anos', '35 a 39 anos', '40 a 44 anos', '45 a 49 anos', '50 a 54 anos', '55 a 59 anos') THEN 'Público Adulto (Mercado de Trabalho)'
        WHEN DS_FAIXA_ETARIA LIKE '%60%' OR DS_FAIXA_ETARIA LIKE '%70%' OR DS_FAIXA_ETARIA LIKE '%80%' OR DS_FAIXA_ETARIA LIKE '%90%' OR DS_FAIXA_ETARIA = '100 anos ou mais' THEN 'Público Sénior (Mobilidade e Saúde)'
        ELSE 'Não Informado'
    END AS Segmento_Estrategico_Campanha
FROM 
    dbo.Staging_Comparecimento;