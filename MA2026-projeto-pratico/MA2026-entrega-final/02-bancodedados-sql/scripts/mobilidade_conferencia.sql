-- =============================================================
-- mobilidade_conferencia.sql
-- Provas de carga, integridade e reconciliação com a Etapa 2.
-- Regra: K1/K3/K4 devem reconciliar; K2 deve retornar zero linhas.
-- Divergências de origem em K5 são mantidas e documentadas, não
-- tratadas como erro de carga.
-- =============================================================

-- K1) Contagem da origem: 33 aceitas + 6 rejeitadas = 39 linhas lidas.
SELECT
    'Linhas lidas (aceitas + rejeitadas)' AS indicador,
    (SELECT COUNT(*) FROM stg_mobilidade_mensal) +
    (SELECT COUNT(*) FROM stg_rejeitados) AS origem,
    39 AS esperado,
    ((SELECT COUNT(*) FROM stg_mobilidade_mensal) +
     (SELECT COUNT(*) FROM stg_rejeitados)) - 39 AS diferenca
UNION ALL
SELECT
    'Registros mensais aceitos',
    (SELECT COUNT(*) FROM stg_mobilidade_mensal),
    (SELECT COUNT(*) FROM tb_mobilidade_mensal),
    (SELECT COUNT(*) FROM tb_mobilidade_mensal) -
    (SELECT COUNT(*) FROM stg_mobilidade_mensal)
UNION ALL
SELECT
    'Registros rejeitados preservados',
    6,
    (SELECT COUNT(*) FROM stg_rejeitados),
    (SELECT COUNT(*) FROM stg_rejeitados) - 6
UNION ALL
SELECT
    'Registros na fato longa',
    (SELECT COUNT(*) FROM stg_mobilidade_mensal) * 3,
    (SELECT COUNT(*) FROM tb_passageiros_grupo),
    (SELECT COUNT(*) FROM tb_passageiros_grupo) -
    (SELECT COUNT(*) FROM stg_mobilidade_mensal) * 3
UNION ALL
SELECT
    'Totais anuais',
    (SELECT COUNT(*) FROM stg_totais_anuais),
    (SELECT COUNT(*) FROM tb_totais_anuais),
    (SELECT COUNT(*) FROM tb_totais_anuais) -
    (SELECT COUNT(*) FROM stg_totais_anuais)
UNION ALL
SELECT
    'Dias no calendário',
    1004,
    (SELECT COUNT(*) FROM tb_calendario),
    (SELECT COUNT(*) FROM tb_calendario) - 1004;

-- K2) Integridade referencial: resultado esperado = nenhuma linha.
PRAGMA foreign_key_check;

-- K3) Órfãs e chaves duplicadas/inconsistentes: ocorrências esperadas = 0.
SELECT 'Passageiros sem calendário' AS teste, COUNT(*) AS ocorrencias
FROM tb_passageiros_grupo p
LEFT JOIN tb_calendario c ON c.data = p.data_mes
WHERE c.data IS NULL
UNION ALL
SELECT 'Passageiros sem grupo', COUNT(*)
FROM tb_passageiros_grupo p
LEFT JOIN tb_grupo g ON g.cod_grupo = p.cod_grupo
WHERE g.cod_grupo IS NULL
UNION ALL
SELECT 'Fatos mensais sem calendário', COUNT(*)
FROM tb_mobilidade_mensal m
LEFT JOIN tb_calendario c ON c.data = m.data_mes
WHERE c.data IS NULL
UNION ALL
SELECT 'Fatos anuais sem grupo', COUNT(*)
FROM tb_totais_anuais a
LEFT JOIN tb_grupo g ON g.cod_grupo = a.cod_grupo
WHERE g.cod_grupo IS NULL
UNION ALL
SELECT 'Fatos anuais sem data de referência', COUNT(*)
FROM tb_totais_anuais a
LEFT JOIN tb_calendario c ON c.data = a.data_inicio_ano
WHERE c.data IS NULL;

-- K4) Reconciliação mensal acumulada: valores vindos da Etapa 2.
-- Diferença entre total publicado e calculado é uma divergência da fonte,
-- não uma diferença de carga.
SELECT
    COUNT(*) AS meses,
    SUM(total_publicado) AS soma_total_publicado,
    SUM(total_calculado) AS soma_total_calculado,
    SUM(diferenca) AS diferenca_acumulada,
    SUM(CASE WHEN status_total = 'Divergente' THEN 1 ELSE 0 END) AS meses_divergentes
FROM tb_mobilidade_mensal;

-- K5) Reconciliação por grupo: soma dos meses x total anual publicado.
SELECT
    a.ano,
    a.cod_grupo,
    g.nome_padronizado AS grupo,
    a.total_anual_publicado,
    a.soma_meses_tratados,
    a.diferenca_anual,
    CASE WHEN a.diferenca_anual = 0 THEN 'OK' ELSE 'Divergente' END AS status_anual
FROM tb_totais_anuais a
JOIN tb_grupo g ON g.cod_grupo = a.cod_grupo
ORDER BY a.ano, a.cod_grupo;

-- K6) Batimento de totais por grupo no período mensal.
SELECT
    cod_grupo,
    grupo,
    COUNT(*) AS meses,
    SUM(passageiros) AS passageiros_periodo,
    ROUND(AVG(participacao_mes) * 100, 2) AS participacao_media_mensal_pct
FROM fato_passageiros_grupo
GROUP BY cod_grupo, grupo
ORDER BY cod_grupo;
