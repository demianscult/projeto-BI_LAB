IF OBJECT_ID('dbo.Fonte_Candidatos_Bruta', 'U') IS NOT NULL
    DROP TABLE dbo.Fonte_Candidatos_Bruta;
GO

CREATE TABLE dbo.Fonte_Candidatos_Bruta (
    DT_GERACAO                     VARCHAR(10)     NOT NULL,
    HH_GERACAO                     VARCHAR(8)      NOT NULL,
    ANO_ELEICAO                    INT             NOT NULL,
    CD_TIPO_ELEICAO                TINYINT         NOT NULL,
    NM_TIPO_ELEICAO                VARCHAR(20)     NOT NULL,
    NR_TURNO                       TINYINT         NOT NULL,
    CD_ELEICAO                     INT             NOT NULL,
    DS_ELEICAO                     VARCHAR(50)     NOT NULL,
    DT_ELEICAO                     VARCHAR(10)     NOT NULL,
    TP_ABRANGENCIA                 VARCHAR(10)     NOT NULL,
    SG_UF                          CHAR(2)         NOT NULL,
    SG_UE                          CHAR(2)         NOT NULL,
    NM_UE                          VARCHAR(20)     NOT NULL,
    CD_CARGO                       TINYINT         NOT NULL,
    DS_CARGO                       VARCHAR(20)     NOT NULL,
    SQ_CANDIDATO                   BIGINT          NOT NULL,
    NR_CANDIDATO                   INT             NOT NULL,
    NM_CANDIDATO                   VARCHAR(80)     NOT NULL,
    NM_URNA_CANDIDATO               VARCHAR(40)     NOT NULL,
    NM_SOCIAL_CANDIDATO            VARCHAR(40)     NOT NULL,
    NR_CPF_CANDIDATO                CHAR(11)        NOT NULL,
    DS_EMAIL                        VARCHAR(100)    NOT NULL,
    CD_SITUACAO_CANDIDATURA        TINYINT         NOT NULL,
    DS_SITUACAO_CANDIDATURA        VARCHAR(20)     NOT NULL,
    TP_AGREMIACAO                   VARCHAR(20)     NOT NULL,
    NR_PARTIDO                      INT             NOT NULL,
    SG_PARTIDO                      VARCHAR(20)     NOT NULL,
    NM_PARTIDO                      VARCHAR(60)     NOT NULL,
    NR_FEDERACAO                    INT             NOT NULL,   -- -1 = sem federação
    NM_FEDERACAO                    VARCHAR(60)     NOT NULL,   -- '#NULO' = sem federação
    SG_FEDERACAO                    VARCHAR(20)     NOT NULL,
    DS_COMPOSICAO_FEDERACAO          VARCHAR(60)     NOT NULL,
    SQ_COLIGACAO                    BIGINT          NOT NULL,
    NM_COLIGACAO                    VARCHAR(30)     NOT NULL,
    DS_COMPOSICAO_COLIGACAO          VARCHAR(250)    NOT NULL,
    SG_UF_NASCIMENTO                VARCHAR(20)     NOT NULL,
    DT_NASCIMENTO                   VARCHAR(10)     NULL,       -- 3 registros vêm vazios
    NR_TITULO_ELEITORAL_CANDIDATO   CHAR(12)        NOT NULL,
    CD_GENERO                       SMALLINT        NOT NULL,  -- -4 = sentinela "não se aplica"
    DS_GENERO                       VARCHAR(20)     NOT NULL,
    CD_GRAU_INSTRUCAO               SMALLINT        NOT NULL,  -- -4 = sentinela "não se aplica"
    DS_GRAU_INSTRUCAO               VARCHAR(40)     NOT NULL,
    CD_ESTADO_CIVIL                 SMALLINT        NOT NULL,  -- -4 = sentinela "não se aplica"
    DS_ESTADO_CIVIL                 VARCHAR(30)     NOT NULL,
    CD_COR_RACA                     CHAR(2)         NOT NULL,
    DS_COR_RACA                     VARCHAR(20)     NOT NULL,
    CD_OCUPACAO                     SMALLINT        NOT NULL,
    DS_OCUPACAO                     VARCHAR(100)    NOT NULL,
    CD_SIT_TOT_TURNO                SMALLINT        NOT NULL,  -- -1 = sentinela "não se aplica"
    DS_SIT_TOT_TURNO                VARCHAR(20)     NOT NULL,

    CONSTRAINT PK_Fonte_Candidatos_Bruta PRIMARY KEY (SQ_CANDIDATO, NR_TURNO)
);
GO

BULK INSERT dbo.Fonte_Candidatos_Bruta
FROM 'C:\Dados\consulta_cand_2022_SP_tratada.csv'
WITH (
    FORMAT          = 'CSV',
    FIRSTROW        = 2,
    FIELDTERMINATOR = ';',
    ROWTERMINATOR   = '0x0a',
    FIELDQUOTE      = '"',
    CODEPAGE        = '65001',
    TABLOCK
);
GO

-- Conferência
SELECT COUNT(*) AS total_linhas FROM dbo.Fonte_Candidatos_Bruta;
-- Deve retornar 3659

-- Confere se a chave composta ficou correta (não deve retornar nenhuma linha)
SELECT SQ_CANDIDATO, NR_TURNO, COUNT(*)
FROM dbo.Fonte_Candidatos_Bruta
GROUP BY SQ_CANDIDATO, NR_TURNO
HAVING COUNT(*) > 1;