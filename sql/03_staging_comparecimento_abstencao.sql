IF OBJECT_ID('dbo.Staging_Comparecimento', 'U') IS NOT NULL
    DROP TABLE dbo.Staging_Comparecimento;
GO

CREATE TABLE dbo.Staging_Comparecimento (
    NR_TURNO INT,
    CD_MUNICIPIO INT,
    NR_ZONA INT,
    CD_GENERO INT,
    DS_GENERO VARCHAR(100),
    CD_FAIXA_ETARIA INT,
    DS_FAIXA_ETARIA VARCHAR(100),
    CD_GRAU_ESCOLARIDADE INT,
    DS_GRAU_ESCOLARIDADE VARCHAR(100),
    QT_APTOS INT,
    QT_COMPARECIMENTO INT,
    QT_ABSTENCAO INT,
    QT_COMPARECIMENTO_DEFICIENCIA INT,
    QT_ABSTENCAO_DEFICIENCIA INT,
    QT_COMPAREC_DEFIC_FACULTATIVO INT,
    QT_ABST_DEFIC_FACULTATIVO INT,
    QT_COMPAREC_DEFIC_OBRIGATORIO INT,
    QT_ABST_DEFIC_OBRIGATORIO INT
);
GO

BULK INSERT dbo.Staging_Comparecimento
FROM 'C:\Dados\Staging_Comparecimento_Abstencao_SP_2022_tratada.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    CODEPAGE = '65001',
    TABLOCK
);
GO


-- VALIDAÇÕES PARA CONFERIR SE DEU CERTO
-- Validação A: Verificar o total de linhas importadas. 
-- (O seu ficheiro original tem 142.956 linhas de dados, excluindo o cabeçalho)
SELECT COUNT(*) AS Total_De_Linhas_Importadas 
FROM dbo.Staging_Comparecimento;
GO

-- Validação B: Visualizar as 10 primeiras linhas para ver se os dados ficaram alinhados nas colunas corretas
SELECT TOP 10 * 
FROM dbo.Staging_Comparecimento;
GO

-- Validação C: Agrupamento para verificar a soma de valores (Garante que os números foram importados como inteiros corretamente)
SELECT 
    DS_GENERO,
    SUM(QT_APTOS) AS Total_Aptos,
    SUM(QT_COMPARECIMENTO) AS Total_Comparecimento,
    SUM(QT_ABSTENCAO) AS Total_Abstencao
FROM 
    dbo.Staging_Comparecimento
GROUP BY 
    DS_GENERO;
GO