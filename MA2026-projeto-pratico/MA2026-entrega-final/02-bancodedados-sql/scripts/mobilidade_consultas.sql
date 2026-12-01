-- =============================================================
-- mobilidade_consultas.sql
-- Consultas analíticas C1-C5 para responder perguntas do projeto.
-- Compatíveis com SQLite 3 e MySQL 8 (sem recursos proprietários).
-- =============================================================

-- C1) Como evoluiu o total mensal de passageiros transportados?
-- Compara o total publicado pela fonte com a soma dos três grupos.
SELECT
    ano_mes,
    total_publicado,
    total_calculado,
    diferenca,
    status_total
FROM fato_mobilidade_mensal
ORDER BY data;

-- C2) Qual grupo de transporte concentrou mais passageiros no período?
-- Ranking por volume total; o desempate é pelo código do grupo.
SELECT
    cod_grupo,
    grupo,
    SUM(passageiros) AS passageiros_periodo,
    ROUND(100.0 * SUM(passageiros) /
        (SELECT SUM(passageiros) FROM fato_passageiros_grupo), 2) AS participacao_periodo_pct,
    ROW_NUMBER() OVER (ORDER BY SUM(passageiros) DESC, cod_grupo) AS ranking
FROM fato_passageiros_grupo
GROUP BY cod_grupo, grupo
ORDER BY passageiros_periodo DESC, cod_grupo;

-- C3) Como a participação dos grupos mudou ao longo dos anos?
-- O denominador é o total dos grupos no mesmo ano.
WITH totais_anuais AS (
    SELECT ano, cod_grupo, grupo, SUM(passageiros) AS passageiros
    FROM fato_passageiros_grupo
    GROUP BY ano, cod_grupo, grupo
)
SELECT
    ano,
    cod_grupo,
    grupo,
    passageiros,
    ROUND(100.0 * passageiros /
        SUM(passageiros) OVER (PARTITION BY ano), 2) AS participacao_ano_pct
FROM totais_anuais
ORDER BY ano, passageiros DESC;

-- C4) Quais meses apresentam divergência entre o total publicado
-- e a soma dos grupos? Preserva-se o dado publicado; não se corrige.
SELECT
    ano_mes,
    total_publicado,
    total_calculado,
    diferenca,
    status_total,
    arquivo_origem,
    linha_origem
FROM fato_mobilidade_mensal
WHERE diferenca <> 0
ORDER BY data;

-- C5) Os totais anuais publicados coincidem com a soma dos meses?
-- Diferenças não nulas são evidências para auditoria da fonte.
SELECT
    ano,
    cod_grupo,
    grupo,
    total_anual_publicado,
    soma_meses_tratados,
    diferenca_anual,
    CASE WHEN diferenca_anual = 0 THEN 'OK' ELSE 'Divergente' END AS status_anual
FROM fato_totais_anuais
ORDER BY ano, cod_grupo;

-- C6) Qual foi a variação percentual do total publicado em relação
-- ao mesmo mês do ano anterior? (somente meses com comparação disponível)
WITH mensal AS (
    SELECT ano, mes, ano_mes, total_publicado
    FROM fato_mobilidade_mensal
)
SELECT
    atual.ano_mes,
    atual.total_publicado,
    anterior.total_publicado AS total_mes_ano_anterior,
    ROUND(100.0 * (atual.total_publicado - anterior.total_publicado) /
        NULLIF(anterior.total_publicado, 0), 2) AS variacao_interanual_pct
FROM mensal atual
LEFT JOIN mensal anterior
    ON anterior.ano = atual.ano - 1
   AND anterior.mes = atual.mes
WHERE anterior.total_publicado IS NOT NULL
ORDER BY atual.ano, atual.mes;
