-- =============================================================
-- mobilidade_views.sql
-- Camada analítica em estrela para consumo pelo Power BI.
-- Execute após mobilidade_carga.sql.
-- =============================================================

DROP VIEW IF EXISTS fato_totais_anuais;
DROP VIEW IF EXISTS fato_passageiros_grupo;
DROP VIEW IF EXISTS fato_mobilidade_mensal;
DROP VIEW IF EXISTS dim_ano;
DROP VIEW IF EXISTS dim_grupo;
DROP VIEW IF EXISTS dim_tempo;

CREATE VIEW dim_tempo AS
SELECT
    data,
    ano,
    mes,
    dia,
    nome_mes,
    ano_mes,
    trimestre,
    dia_semana,
    eh_inicio_mes,
    (ano * 100 + mes) AS mes_ordem
FROM tb_calendario;

-- Dimensão de ano para filtrar simultaneamente calendário mensal e fato anual.
CREATE VIEW dim_ano AS
SELECT
    ano,
    MIN(data) AS data_inicio_ano,
    MAX(data) AS data_fim_ano
FROM tb_calendario
GROUP BY ano;

CREATE VIEW dim_grupo AS
SELECT
    cod_grupo,
    grupo_transporte,
    nome_padronizado AS grupo,
    categoria,
    unidade
FROM tb_grupo;

-- Grão: um registro por mês.
CREATE VIEW fato_mobilidade_mensal AS
SELECT
    m.data_mes AS data,
    c.ano,
    c.mes,
    c.ano_mes,
    m.total_publicado,
    m.total_calculado,
    m.diferenca,
    m.status_total,
    m.grupo_estrutural,
    m.grupo_articulacao,
    m.grupo_distribuicao,
    m.arquivo_origem,
    m.linha_origem
FROM tb_mobilidade_mensal m
JOIN tb_calendario c ON c.data = m.data_mes;

-- Grão: um registro por mês e grupo (33 meses x 3 grupos = 99 linhas).
CREATE VIEW fato_passageiros_grupo AS
SELECT
    p.data_mes AS data,
    c.ano,
    c.mes,
    c.ano_mes,
    p.cod_grupo,
    g.nome_padronizado AS grupo,
    g.categoria,
    p.passageiros,
    p.participacao_mes
FROM tb_passageiros_grupo p
JOIN tb_calendario c ON c.data = p.data_mes
JOIN tb_grupo g ON g.cod_grupo = p.cod_grupo;

-- Grão: um registro por ano e grupo (9 linhas).
CREATE VIEW fato_totais_anuais AS
SELECT
    a.ano,
    a.data_inicio_ano,
    a.cod_grupo,
    g.nome_padronizado AS grupo,
    a.total_anual_publicado,
    a.soma_meses_tratados,
    a.diferenca_anual
FROM tb_totais_anuais a
JOIN tb_grupo g ON g.cod_grupo = a.cod_grupo;
