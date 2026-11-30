IF OBJECT_ID('dbo.Staging_Votacao', 'U') IS NOT NULL
    DROP TABLE dbo.Staging_Votacao;
GO

CREATE TABLE dbo.Staging_Votacao (
    ANO_ELEICAO                INT             NOT NULL,
    NR_TURNO                   TINYINT         NOT NULL,
    CD_ELEICAO                 INT             NOT NULL,
    TP_ABRANGENCIA              CHAR(1)         NOT NULL,
    CD_MUNICIPIO                INT             NOT NULL,
    NM_MUNICIPIO                VARCHAR(60)     NOT NULL,
    NR_ZONA                     INT             NOT NULL,
    NR_SECAO                    INT             NOT NULL,
    CD_CARGO                    TINYINT         NOT NULL,
    DS_CARGO                    VARCHAR(50)     NOT NULL,
    NR_VOTAVEL                  INT             NOT NULL,
    NM_VOTAVEL                  VARCHAR(100)    NOT NULL,
    QT_VOTOS                    INT             NOT NULL,
    NR_LOCAL_VOTACAO            INT             NOT NULL,
    SQ_CANDIDATO                 BIGINT          NOT NULL,
    NM_LOCAL_VOTACAO            VARCHAR(120)    NOT NULL,
    DS_LOCAL_VOTACAO_ENDERECO   VARCHAR(150)    NOT NULL
);
GO

BULK INSERT dbo.Staging_Votacao
FROM 'C:\Dados\Staging_Votacao_TSE_2022_Tratada.csv'
WITH (
    FIRSTROW        = 2,
    FIELDTERMINATOR = ';',
    ROWTERMINATOR   = '0x0a',
    CODEPAGE        = '65001',
    TABLOCK
);
GO

SELECT COUNT(*) AS total_linhas FROM dbo.Staging_Votacao;
