-- =============================================================
-- mobilidade_carga.sql
-- Carrega a base tratada disponibilizada pela Etapa 2 (Power Query).
-- Os valores foram transpostos das tabelas fMobilidade, dGrupo,
-- fTotaisAnuais e Rejeitados do arquivo Mobilidade_02_PowerQuery.xlsx.
-- Não corrige as divergências de origem: elas permanecem auditáveis.
-- Execute após mobilidade_ddl.sql.
-- =============================================================

PRAGMA foreign_keys = ON;
SAVEPOINT carga_mobilidade;

-- Limpa na ordem correta para permitir reexecução.
DELETE FROM tb_totais_anuais;
DELETE FROM tb_passageiros_grupo;
DELETE FROM tb_mobilidade_mensal;
DELETE FROM tb_calendario;
DELETE FROM tb_grupo;
DELETE FROM stg_totais_anuais;
DELETE FROM stg_rejeitados;
DELETE FROM stg_mobilidade_mensal;

-- Dimensão de grupos conforme dGrupo (Etapa 2).
INSERT INTO tb_grupo
    (cod_grupo, grupo_transporte, nome_padronizado, categoria, unidade)
VALUES
    ('EST', 'Grupo Estrutural', 'Estrutural', 'Ônibus urbano', 'passageiros/mês'),
    ('ART', 'Grupo Local de Articulação Regional', 'Articulação regional', 'Ônibus urbano', 'passageiros/mês'),
    ('DIS', 'Grupo Local de Distribuição', 'Distribuição', 'Ônibus urbano', 'passageiros/mês');

-- Staging mensal: 33 períodos válidos, jan/2024 a set/2026.
INSERT INTO stg_mobilidade_mensal
    (chave_periodo,data_mes,ano,mes,grupo_estrutural,grupo_articulacao,grupo_distribuicao,total_publicado,total_calculado,diferenca,status_total,part_estrutural,part_articulacao,part_distribuicao,cod_grupo_referencia,grupo_referencia,categoria,arquivo_origem,linha_origem)
VALUES
('2024-01', '2024-01-01', 2024, 1, 52192455, 38114738, 67620580, 157927773, 157927773, 0, 'OK', 0.330483068358091, 0.241342844744604, 0.428174086897306, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 2),
('2024-02', '2024-02-01', 2024, 2, 55127009, 41034158, 71424871, 167586038, 167586038, 0, 'OK', 0.32894750456479, 0.244854275986881, 0.426198219448329, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 3),
('2024-03', '2024-03-01', 2024, 3, 59960019, 45494592, 77439689, 182894300, 182894300, 0, 'OK', 0.327839735847427, 0.248748003628325, 0.423412260524248, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 4),
('2024-04', '2024-04-01', 2024, 4, 62076320, 47695180, 79262399, 189033899, 189033899, 0, 'OK', 0.328387238100612, 0.252310195432196, 0.419302566467192, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 5),
('2024-05', '2024-05-01', 2024, 5, 60742151, 46497948, 78308168, 185548267, 185548267, 0, 'OK', 0.327365768390604, 0.250597587095761, 0.422036644513635, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 6),
('2024-06', '2024-06-01', 2024, 6, 59334975, 45430418, 76676334, 181441727, 181441727, 0, 'OK', 0.327019456775783, 0.250385723015081, 0.422594820209135, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 7),
('2024-07', '2024-07-01', 2024, 7, 57851224, 43011068, 73688786, 174551078, 174551078, 0, 'OK', 0.331428626295851, 0.246409638329475, 0.422161735374674, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 8),
('2024-08', '2024-08-01', 2024, 8, 63180602, 48562677, 80774823, 192518102, 192518102, 0, 'OK', 0.328180058621189, 0.25224992608747, 0.419570015291341, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 9),
('2024-09', '2024-09-01', 2024, 9, 60958004, 47215601, 78356753, 186530358, 186530358, 0, 'OK', 0.326799372786279, 0.253125558253633, 0.420075068960089, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 10),
('2024-10', '2024-10-01', 2024, 10, 64207448, 49916872, 82882902, 197007222, 197007222, 0, 'OK', 0.325914183998798, 0.253375848322962, 0.420709967678241, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 11),
('2024-11', '2024-11-01', 2024, 11, 58507955, 45248996, 76254567, 180011518, 180011518, 0, 'OK', 0.325023396558436, 0.251367226401591, 0.423609377039974, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 12),
('2024-12', '2024-12-01', 2024, 12, 54425172, 41103077, 70271903, 165800152, 165800152, 0, 'OK', 0.328257672526139, 0.247907354150073, 0.423834973323788, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2024.xlsx', 13),
('2025-01', '2025-01-01', 2025, 1, 54169494, 39923472, 67219597, 161312563, 161312563, 0, 'OK', 0.335804558507945, 0.247491399662406, 0.41670404182965, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 2),
('2025-02', '2025-02-01', 2025, 2, 56743897, 43152578, 71010442, 170906917, 170906917, 0, 'OK', 0.332016386440345, 0.252491699911713, 0.415491913647942, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 3),
('2025-03', '2025-03-01', 2025, 3, 59290288, 45132143, 74258194, 178680625, 178680625, 0, 'OK', 0.331822703216983, 0.252585544739392, 0.415591752043625, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 4),
('2025-04', '2025-04-01', 2025, 4, 59282594, 45210681, 73545543, 178038818, 178038818, 0, 'OK', 0.332975666014588, 0.253937211602921, 0.413087122382491, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 5),
('2025-05', '2025-05-01', 2025, 5, 61981355, 47255518, 77043883, 186280756, 186280756, 0, 'OK', 0.332730853851592, 0.253679011266199, 0.41359013488221, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 6),
('2025-06', '2025-06-01', 2025, 6, 57204228, 43683023, 71139190, 172026441, 172026441, 0, 'OK', 0.332531601929729, 0.253932027809609, 0.413536370260662, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 7),
('2025-07', '2025-07-01', 2025, 7, 58225287, 43429838, 71203437, 172858562, 172858562, 0, 'OK', 0.336837737895795, 0.251244933994071, 0.411917328110134, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 8),
('2025-08', '2025-08-01', 2025, 8, 61521378, 46919695, 75982685, 184423758, 184423758, 0, 'OK', 0.333587053355675, 0.254412422286721, 0.412000524357605, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 9),
('2025-09', '2025-09-01', 2025, 9, 62069302, 47537629, 76520394, 186127325, 186127325, 0, 'OK', 0.333477644940097, 0.255403815640718, 0.411118539419185, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 10),
('2025-10', '2025-10-01', 2025, 10, 63430652, 48638785, 78310965, 190380402, 190380402, 0, 'OK', 0.333178474956682, 0.255482100515787, 0.411339424527531, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 11),
('2025-11', '2025-11-01', 2025, 11, 57206639, 44148126, 71769803, 173124568, 173124568, 0, 'OK', 0.330436284467725, 0.255007862315648, 0.414555853216627, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 12),
('2025-12', '2025-12-01', 2025, 12, 53423203, 40529996, 67511938, 161465137, 161465137, 0, 'OK', 0.330865250496768, 0.251013913920006, 0.418120835583226, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2025.xlsx', 13),
('2026-01', '2026-01-01', 2026, 1, 51514471, 38430307, 63385769, 153330547, 153330547, 0, 'OK', 0.335970046464388, 0.250636991466547, 0.413392962069065, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 2),
('2026-02', '2026-02-01', 2026, 2, 51347514, 39563758, 64406892, 155318164, 155318164, 0, 'OK', 0.330595679717151, 0.254727180524745, 0.414677139758103, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 3),
('2026-03', '2026-03-01', 2026, 3, 61047934, 47947785, 76364302, 185360021, 185360021, 0, 'OK', 0.329347901832618, 0.258673821578818, 0.411978276588564, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 4),
('2026-04', '2026-04-01', 2026, 4, 56527928, 44235547, 71535802, 172299277, 172299277, 0, 'OK', 0.328079890898207, 0.256736695418635, 0.415183413683158, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 5),
('2026-05', '2026-05-01', 2026, 5, 57846226, 44853732, 72637011, 175336969, 175336969, 0, 'OK', 0.329914600040793, 0.25581445975606, 0.414270940203147, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 6),
('2026-06', '2026-06-01', 2026, 6, 55333357, 42908220, 69516584, 167758161, 167758161, 0, 'OK', 0.329840030852508, 0.255774263047626, 0.414385706099866, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 7),
('2026-07', '2026-07-01', 2026, 7, 55805771, 42455211, 69014748, 167265730, 167275730, 10000, 'Divergente', 0.333615468304936, 0.253803770576879, 0.412580761118185, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 8),
('2026-08', '2026-08-01', 2026, 8, 59084333, 46024785, 73714862, 178823980, 178823980, 0, 'OK', 0.33040497700588, 0.25737479391746, 0.41222022907666, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 9),
('2026-09', '2026-09-01', 2026, 9, 56049514, 43624721, 59256398, 168930633, 158930633, -10000000, 'Divergente', 0.352666524646636, 0.274489065931047, 0.372844409422317, 'DIS', 'Distribuição', 'Ônibus urbano', 'sptrans_2026.xlsx', 10);

-- Staging dos registros rejeitados pelo Power Query (6 linhas).
-- São mantidos para rastreabilidade, mas não entram nas tabelas fato.
INSERT INTO stg_rejeitados
    (arquivo_origem, linha_origem, ano, mes, grupo_estrutural,
     grupo_articulacao, grupo_distribuicao, total_publicado, motivo)
VALUES
('sptrans_2025.xlsx', 14, NULL, NULL, NULL, NULL, NULL, NULL, 'Linha em branco'),
('sptrans_2025.xlsx', 15, 2025, 12, 53423203, 40529996, 67511938, 161465137, 'Período duplicado'),
('sptrans_2025.xlsx', 16, 2025, 13, 50000000, 40000000, 60000000, 150000000, 'Data ou mês inválido'),
('sptrans_2025.xlsx', 17, 2025, 11, NULL, 44148126, 71769803, 173124568, 'Campo obrigatório vazio'),
('sptrans_2026.xlsx', 11, 2026, 10, 'n/d', 42000000, 68000000, 165000000, 'Valor não numérico'),
('sptrans_2026.xlsx', 12, 2026, 11, 0, 0, 0, 0, 'Valores zerados ou negativos');

-- Staging de totais anuais publicados pela fonte SPTrans.
INSERT INTO stg_totais_anuais
    (ano, cod_grupo, grupo_padronizado, total_anual_publicado,
     soma_meses_tratados, diferenca_anual, data_inicio_ano)
VALUES
(2024, 'EST', 'Estrutural', 708563334, 708563334, 0, '2024-01-01'),
(2024, 'ART', 'Articulação regional', 539325325, 539325325, 0, '2024-01-01'),
(2024, 'DIS', 'Distribuição', 912961775, 912961775, 0, '2024-01-01'),
(2025, 'EST', 'Estrutural', 704548316, 704548317, 1, '2025-01-01'),
(2025, 'ART', 'Articulação regional', 535561483, 535561484, 1, '2025-01-01'),
(2025, 'DIS', 'Distribuição', 875516073, 875516071, -2, '2025-01-01'),
(2026, 'EST', 'Estrutural', 504557048, 504557048, 0, '2026-01-01'),
(2026, 'ART', 'Articulação regional', 390034066, 390044066, 10000, '2026-01-01'),
(2026, 'DIS', 'Distribuição', 629832368, 619832368, -10000000, '2026-01-01');

-- Calendário diário contínuo: 01/01/2024 a 30/09/2026.
WITH RECURSIVE dias(data) AS (
    SELECT '2024-01-01'
    UNION ALL
    SELECT date(data, '+1 day')
    FROM dias
    WHERE data < '2026-09-30'
)
INSERT INTO tb_calendario
    (data, ano, mes, dia, nome_mes, ano_mes, trimestre, dia_semana, eh_inicio_mes)
SELECT
    data,
    CAST(strftime('%Y', data) AS INTEGER),
    CAST(strftime('%m', data) AS INTEGER),
    CAST(strftime('%d', data) AS INTEGER),
    CASE strftime('%m', data)
        WHEN '01' THEN 'Janeiro' WHEN '02' THEN 'Fevereiro'
        WHEN '03' THEN 'Março' WHEN '04' THEN 'Abril'
        WHEN '05' THEN 'Maio' WHEN '06' THEN 'Junho'
        WHEN '07' THEN 'Julho' WHEN '08' THEN 'Agosto'
        WHEN '09' THEN 'Setembro' WHEN '10' THEN 'Outubro'
        WHEN '11' THEN 'Novembro' WHEN '12' THEN 'Dezembro'
    END,
    strftime('%Y-%m', data),
    'T' || CAST(((CAST(strftime('%m', data) AS INTEGER) - 1) / 3) + 1 AS INTEGER),
    CASE strftime('%w', data)
        WHEN '0' THEN 'Domingo' WHEN '1' THEN 'Segunda-feira'
        WHEN '2' THEN 'Terça-feira' WHEN '3' THEN 'Quarta-feira'
        WHEN '4' THEN 'Quinta-feira' WHEN '5' THEN 'Sexta-feira'
        WHEN '6' THEN 'Sábado'
    END,
    CASE WHEN strftime('%d', data) = '01' THEN 1 ELSE 0 END
FROM dias;

-- Fato mensal: uma linha por período, preservando os totais publicados.
INSERT INTO tb_mobilidade_mensal
    (data_mes, total_publicado, total_calculado, diferenca, status_total,
     grupo_estrutural, grupo_articulacao, grupo_distribuicao,
     arquivo_origem, linha_origem)
SELECT
    data_mes, total_publicado, total_calculado, diferenca, status_total,
    grupo_estrutural, grupo_articulacao, grupo_distribuicao,
    arquivo_origem, linha_origem
FROM stg_mobilidade_mensal;

-- Fato em formato longo: 3 grupos por mês, 99 linhas no total.
INSERT INTO tb_passageiros_grupo
    (data_mes, cod_grupo, passageiros, participacao_mes)
SELECT data_mes, 'EST', grupo_estrutural,
       1.0 * grupo_estrutural / total_calculado
FROM stg_mobilidade_mensal
UNION ALL
SELECT data_mes, 'ART', grupo_articulacao,
       1.0 * grupo_articulacao / total_calculado
FROM stg_mobilidade_mensal
UNION ALL
SELECT data_mes, 'DIS', grupo_distribuicao,
       1.0 * grupo_distribuicao / total_calculado
FROM stg_mobilidade_mensal;

-- Fato anual: valores publicados e soma mensal conforme fTotaisAnuais.
INSERT INTO tb_totais_anuais
    (ano, data_inicio_ano, cod_grupo, total_anual_publicado,
     soma_meses_tratados, diferenca_anual)
SELECT
    ano, data_inicio_ano, cod_grupo, total_anual_publicado,
    soma_meses_tratados, diferenca_anual
FROM stg_totais_anuais;

RELEASE SAVEPOINT carga_mobilidade;
