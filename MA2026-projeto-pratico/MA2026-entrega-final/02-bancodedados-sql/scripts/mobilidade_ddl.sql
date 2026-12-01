-- =============================================================
-- mobilidade_ddl.sql
-- Projeto: Análise e Monitoramento do Transporte Público por Ônibus em São Paulo
-- SGBD de referência: SQLite 3
-- Recria a estrutura do banco do zero. A execução remove as tabelas/views
-- anteriores deste projeto; execute antes de mobilidade_carga.sql.
-- =============================================================

PRAGMA foreign_keys = OFF;

DROP VIEW IF EXISTS fato_totais_anuais;
DROP VIEW IF EXISTS fato_passageiros_grupo;
DROP VIEW IF EXISTS fato_mobilidade_mensal;
DROP VIEW IF EXISTS dim_ano;
DROP VIEW IF EXISTS dim_grupo;
DROP VIEW IF EXISTS dim_tempo;

DROP TABLE IF EXISTS tb_totais_anuais;
DROP TABLE IF EXISTS tb_passageiros_grupo;
DROP TABLE IF EXISTS tb_mobilidade_mensal;
DROP TABLE IF EXISTS tb_calendario;
DROP TABLE IF EXISTS tb_grupo;
DROP TABLE IF EXISTS stg_totais_anuais;
DROP TABLE IF EXISTS stg_rejeitados;
DROP TABLE IF EXISTS stg_mobilidade_mensal;

PRAGMA foreign_keys = ON;

-- Staging: 33 registros aceitos do resultado fMobilidade do Power Query.
CREATE TABLE stg_mobilidade_mensal (
    chave_periodo TEXT NOT NULL,
    data_mes TEXT NOT NULL,
    ano INTEGER NOT NULL,
    mes INTEGER NOT NULL CHECK (mes BETWEEN 1 AND 12),
    grupo_estrutural INTEGER NOT NULL CHECK (grupo_estrutural > 0),
    grupo_articulacao INTEGER NOT NULL CHECK (grupo_articulacao > 0),
    grupo_distribuicao INTEGER NOT NULL CHECK (grupo_distribuicao > 0),
    total_publicado INTEGER NOT NULL CHECK (total_publicado > 0),
    total_calculado INTEGER NOT NULL,
    diferenca INTEGER NOT NULL,
    status_total TEXT NOT NULL CHECK (status_total IN ('OK', 'Divergente')),
    part_estrutural REAL NOT NULL,
    part_articulacao REAL NOT NULL,
    part_distribuicao REAL NOT NULL,
    cod_grupo_referencia TEXT NOT NULL,
    grupo_referencia TEXT NOT NULL,
    categoria TEXT NOT NULL,
    arquivo_origem TEXT NOT NULL,
    linha_origem INTEGER NOT NULL,
    CONSTRAINT pk_stg_mobilidade PRIMARY KEY (chave_periodo)
);

-- Linhas rejeitadas no Power Query são preservadas para auditoria,
-- sem contaminar a fato analítica.
CREATE TABLE stg_rejeitados (
    arquivo_origem TEXT NOT NULL,
    linha_origem INTEGER NOT NULL,
    ano TEXT,
    mes TEXT,
    grupo_estrutural TEXT,
    grupo_articulacao TEXT,
    grupo_distribuicao TEXT,
    total_publicado TEXT,
    motivo TEXT NOT NULL,
    CONSTRAINT pk_stg_rejeitados PRIMARY KEY (arquivo_origem, linha_origem)
);

CREATE TABLE stg_totais_anuais (
    ano INTEGER NOT NULL,
    cod_grupo TEXT NOT NULL,
    grupo_padronizado TEXT NOT NULL,
    total_anual_publicado INTEGER NOT NULL,
    soma_meses_tratados INTEGER NOT NULL,
    diferenca_anual INTEGER NOT NULL,
    data_inicio_ano TEXT NOT NULL,
    CONSTRAINT pk_stg_totais_anuais PRIMARY KEY (ano, cod_grupo)
);

-- Dimensões
CREATE TABLE tb_grupo (
    cod_grupo TEXT NOT NULL,
    grupo_transporte TEXT NOT NULL,
    nome_padronizado TEXT NOT NULL,
    categoria TEXT NOT NULL,
    unidade TEXT NOT NULL,
    CONSTRAINT pk_tb_grupo PRIMARY KEY (cod_grupo),
    CONSTRAINT uq_tb_grupo_nome UNIQUE (nome_padronizado)
);

-- Calendário diário contínuo, mesmo com fatos de granularidade mensal.
CREATE TABLE tb_calendario (
    data TEXT NOT NULL,
    ano INTEGER NOT NULL,
    mes INTEGER NOT NULL CHECK (mes BETWEEN 1 AND 12),
    dia INTEGER NOT NULL CHECK (dia BETWEEN 1 AND 31),
    nome_mes TEXT NOT NULL,
    ano_mes TEXT NOT NULL,
    trimestre TEXT NOT NULL,
    dia_semana TEXT NOT NULL,
    eh_inicio_mes INTEGER NOT NULL CHECK (eh_inicio_mes IN (0, 1)),
    CONSTRAINT pk_tb_calendario PRIMARY KEY (data)
);

-- Fato mensal: uma linha por mês, com os totais publicados e calculados.
CREATE TABLE tb_mobilidade_mensal (
    data_mes TEXT NOT NULL,
    total_publicado INTEGER NOT NULL,
    total_calculado INTEGER NOT NULL,
    diferenca INTEGER NOT NULL,
    status_total TEXT NOT NULL CHECK (status_total IN ('OK', 'Divergente')),
    grupo_estrutural INTEGER NOT NULL,
    grupo_articulacao INTEGER NOT NULL,
    grupo_distribuicao INTEGER NOT NULL,
    arquivo_origem TEXT NOT NULL,
    linha_origem INTEGER NOT NULL,
    CONSTRAINT pk_tb_mobilidade_mensal PRIMARY KEY (data_mes),
    CONSTRAINT fk_mob_calendario FOREIGN KEY (data_mes) REFERENCES tb_calendario(data)
);

-- Fato longa: uma linha por mês e grupo de transporte (33 x 3 = 99).
CREATE TABLE tb_passageiros_grupo (
    data_mes TEXT NOT NULL,
    cod_grupo TEXT NOT NULL,
    passageiros INTEGER NOT NULL CHECK (passageiros > 0),
    participacao_mes REAL NOT NULL CHECK (participacao_mes BETWEEN 0 AND 1),
    CONSTRAINT pk_tb_passageiros_grupo PRIMARY KEY (data_mes, cod_grupo),
    CONSTRAINT fk_pg_calendario FOREIGN KEY (data_mes) REFERENCES tb_calendario(data),
    CONSTRAINT fk_pg_grupo FOREIGN KEY (cod_grupo) REFERENCES tb_grupo(cod_grupo)
);

-- Fato anual: total anual publicado versus soma dos meses tratados.
CREATE TABLE tb_totais_anuais (
    ano INTEGER NOT NULL,
    data_inicio_ano TEXT NOT NULL,
    cod_grupo TEXT NOT NULL,
    total_anual_publicado INTEGER NOT NULL,
    soma_meses_tratados INTEGER NOT NULL,
    diferenca_anual INTEGER NOT NULL,
    CONSTRAINT pk_tb_totais_anuais PRIMARY KEY (ano, cod_grupo),
    CONSTRAINT fk_ta_calendario FOREIGN KEY (data_inicio_ano) REFERENCES tb_calendario(data),
    CONSTRAINT fk_ta_grupo FOREIGN KEY (cod_grupo) REFERENCES tb_grupo(cod_grupo)
);

-- Índices usados nas junções e filtros analíticos.
CREATE INDEX ix_mobilidade_status_data ON tb_mobilidade_mensal(status_total, data_mes);
CREATE INDEX ix_passageiros_grupo_data ON tb_passageiros_grupo(cod_grupo, data_mes);
CREATE INDEX ix_passageiros_data ON tb_passageiros_grupo(data_mes);
CREATE INDEX ix_totais_anuais_grupo ON tb_totais_anuais(cod_grupo, ano);
