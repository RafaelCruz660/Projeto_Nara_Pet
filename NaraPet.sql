-- =====================================================
-- PROJETO NARAPET - CONSULTAS SQL
-- Tabelas: fato_vendas, dim_produto, dim_cliente, dim_canal
-- Cada linha da fato_vendas é um item vendido
-- Mediana e correlação foram calculadas no Python (notebook)
-- =====================================================


-- =====================================================
-- PERGUNTA 1 - TICKET MÉDIO
-- =====================================================
-- MEDIA E MEDIANA TOTAL DA EMPRESA NATA PET
WITH dados AS (
    SELECT
        valor_total,
        ROW_NUMBER() OVER (ORDER BY valor_total) AS posicao,
        COUNT(*) OVER () AS total, AVG(valor_total) OVER (
        ) AS media
    FROM vendas v
    
    WHERE valor_total IS NOT NULL
)
SELECT  ROUND(AVG(media),2)as media, 
    ROUND(AVG(valor_total),2 ) AS mediana
FROM dados 
WHERE posicao IN (
    FLOOR((total + 1) / 2),
    FLOOR((total + 2) / 2)
);
 -- tiket médio e mediana por canal 
 WITH dados AS (
    SELECT
        l.nome,
        valor_total,
        ROW_NUMBER() OVER (
            PARTITION BY l.nome
            ORDER BY valor_total
        ) AS posicao,
        COUNT(*) OVER (
            PARTITION BY l.nome
        ) AS total, AVG(valor_total) OVER (
            PARTITION BY l.nome
        ) AS media
    FROM vendas v
   
    JOIN lojas l on l.id_canal = v.id_canal
    WHERE valor_total IS NOT NULL
)
SELECT
    nome, 
    ROUND(AVG(media),2)as media, 
    ROUND(AVG(valor_total),2 ) AS mediana
FROM dados 
WHERE posicao IN (
    FLOOR((total + 1) / 2),
    FLOOR((total + 2) / 2)
)
GROUP BY nome
ORDER BY nome;

-- Ticket médio e mediana por canal e categoria
WITH dados AS (
    SELECT
        l.nome, p.categoria,
        valor_total,
        ROW_NUMBER() OVER (
            PARTITION BY l.nome, p.categoria
            ORDER BY valor_total
        ) AS posicao,
        COUNT(*) OVER (
            PARTITION BY l.nome, p.categoria
        ) AS total, AVG(valor_total) OVER (
            PARTITION BY l.nome, p.categoria
        ) AS media
    FROM vendas v
    JOIN produtos p on p.id_produto = v.id_produto
    JOIN lojas l on l.id_canal = v.id_canal
    WHERE valor_total IS NOT NULL
)
SELECT
    nome, categoria, ROUND(AVG(media),2)as media, 
    ROUND(AVG(valor_total),2 ) AS mediana
FROM dados 
WHERE posicao IN (
    FLOOR((total + 1) / 2),
    FLOOR((total + 2) / 2)
)
GROUP BY nome, categoria
ORDER BY nome, categoria;


-- Média e Mediana por categoria
WITH dados AS (
    SELECT
         p.categoria,
        valor_total,
        ROW_NUMBER() OVER (
            PARTITION By p.categoria
            ORDER BY valor_total
        ) AS posicao,
        COUNT(*) OVER (
            PARTITION BY  p.categoria
        ) AS total, AVG(valor_total) OVER (
            PARTITION BY  p.categoria
        ) AS media
    FROM vendas v
    JOIN produtos p on p.id_produto = v.id_produto
    WHERE valor_total IS NOT NULL
)
SELECT
     categoria, ROUND(AVG(media),2)as media, 
    ROUND(AVG(valor_total),2 ) AS mediana
FROM dados 
WHERE posicao IN (
    FLOOR((total + 1) / 2),
    FLOOR((total + 2) / 2)
)
GROUP BY  categoria
ORDER BY categoria;

-- Ticket médio por canal só de Pessoa Física
SELECT l.nome,
       ROUND(AVG(v.valor_total), 2) AS ticket_medio_pf
FROM vendas v
JOIN lojas l ON v.id_canal = l.id_canal
JOIN clientes cl ON v.id_cliente = cl.id_cliente
WHERE cl.tipo_cliente = 'Pessoa Física' 
GROUP BY l.nome
ORDER BY ticket_medio_pf DESC;

-- =====================================================
-- PERGUNTA 2 - COMPRAS FORA DO PADRÃO
-- =====================================================

-- Maior valor pago por uma Pessoa Física em um item, Pessoa física tem a menor média em compras 
SELECT cl.tipo_cliente, MAX(v.valor_total) AS maior_item_pf
FROM vendas v
JOIN clientes cl ON v.id_cliente = cl.id_cliente
WHERE cl.tipo_cliente = 'Pessoa Física';

-- Maior valor gasto por canda cliente em cada uma das categorias
SELECT cl.tipo_cliente, p.categoria,  MAX(v.valor_total) AS maior_item_pf, avg(valor_total) as media
FROM vendas v
JOIN produtos p ON p.id_produto = v.id_produto
JOIN clientes cl ON v.id_cliente = cl.id_cliente
GROUP BY cl.tipo_cliente, p.categoria;

-- Média e mediana de compras cliente por categoria e canal 
WITH dados AS (
    SELECT
        c.tipo_cliente, l.nome, p.categoria,
        valor_total,
        ROW_NUMBER() OVER (
            PARTITION BY c.tipo_cliente, l.nome, p.categoria
            ORDER BY valor_total
        ) AS posicao,
        COUNT(*) OVER (
            PARTITION BY c.tipo_cliente, l.nome, p.categoria
        ) AS total, AVG(valor_total) OVER (
            PARTITION BY c.tipo_cliente, l.nome, p.categoria
        ) AS media
    FROM vendas v
    JOIN produtos p on p.id_produto = v.id_produto
    JOIN lojas l on l.id_canal = v.id_canal
    JOIN clientes c on c.id_cliente = v.id_cliente
    WHERE valor_total IS NOT NULL
)
SELECT
    tipo_cliente, nome, categoria, ROUND(AVG(media),2)as media, 
    ROUND(AVG(valor_total),2 ) AS mediana
FROM dados 
WHERE posicao IN (
    FLOOR((total + 1) / 2),
    FLOOR((total + 2) / 2)
)
GROUP BY tipo_cliente, nome, categoria
ORDER BY tipo_cliente, nome, categoria;

-- Quem compra acima de R$ 217,90 (maior item de Pessoa Física)
SELECT cl.tipo_cliente,
       COUNT(*) AS clientes
FROM vendas v
JOIN clientes cl ON v.id_cliente = cl.id_cliente
WHERE v.valor_total > 217.90
GROUP BY cl.tipo_cliente;
-- Média de preço por item 
SELECT categoria, avg(preco_tabela) as media_preco
from produtos
group by categoria
order by media_preco desc;

-- Perfil de cada tipo de cliente
SELECT cl.tipo_cliente,
       COUNT(DISTINCT v.id_cliente) AS clientes,
       COUNT(*) AS itens,
       ROUND(SUM(v.valor_total), 2) AS faturamento,
       ROUND(AVG(v.valor_total), 2) AS ticket_medio,
       ROUND(AVG(v.quantidade), 1) AS unidades_por_item,
       ROUND(AVG(v.desconto_pct), 1) AS desconto_medio,
       ROUND(AVG(v.nota_avaliacao), 2) AS nota_media
FROM vendas v
JOIN clientes cl ON v.id_cliente = cl.id_cliente
GROUP BY cl.tipo_cliente
ORDER BY ticket_medio DESC;

-- Abrigos e Criadores: categoria e canal
SELECT c.tipo_cliente,
       p.categoria,
       l.nome,
       COUNT(*) AS itens,
       ROUND(SUM(v.valor_total), 2) AS faturamento
FROM vendas v
JOIN clientes c ON v.id_cliente = c.id_cliente
JOIN produtos p ON v.id_produto = p.id_produto
JOIN lojas l ON v.id_canal = l.id_canal
WHERE c.tipo_cliente IN ('Abrigo', 'Criador')
GROUP BY c.tipo_cliente, p.categoria, l.nome
ORDER BY faturamento DESC;

-- Abrigos e Criadores: faturamento por ano
SELECT SUBSTRING(v.data_venda, 1, 4) AS ano,
       ROUND(SUM(v.valor_total), 2) AS faturamento
FROM vendas v
JOIN clientes c ON v.id_cliente = c.id_cliente
WHERE c.tipo_cliente IN ('Abrigo', 'Criador')
GROUP BY SUBSTRING(v.data_venda, 1, 4)
ORDER BY ano;


-- =====================================================
-- PERGUNTA 3 - ESTABILIDADE DOS CANAIS
-- =====================================================

-- Nota, notas ruins e prazo por canal
SELECT c.tipo_cliente,
       ROUND(AVG(v.nota_avaliacao), 2) AS nota_media,
       SUM(CASE WHEN v.nota_avaliacao <= 2 THEN 1 ELSE 0 END) AS notas_ruins,
       COUNT(*) AS itens,
       ROUND(AVG(v.prazo_entrega_dias), 1) AS prazo_medio,
       MAX(v.prazo_entrega_dias) AS prazo_maximo
FROM vendas v
JOIN clientes c ON v.id_cliente = c.id_cliente
GROUP BY c.tipo_cliente
ORDER BY nota_media;

-- Nota e prazo por canal e ano
SELECT l.nome,
       SUBSTRING(v.data_venda, 1, 4) AS ano,
       ROUND(AVG(v.nota_avaliacao), 2) AS nota_media,
       ROUND(AVG(v.prazo_entrega_dias), 2) AS prazo_medio
FROM vendas v
JOIN lojas l ON v.id_canal = l.id_canal
GROUP BY l.nome, SUBSTRING(v.data_venda, 1, 4)
ORDER BY l.nome, ano;


-- =====================================================
-- PERGUNTA 4 - DESCONTO E ENTREGA
-- =====================================================

-- Desconto x unidades e nota (só Pessoa Física)
SELECT v.desconto_pct, c.tipo_cliente,
       COUNT(*) AS itens,
       ROUND(AVG(v.quantidade), 2) AS unidades_por_item,
       ROUND(avg(valor_total),2) AS media_compra,
       ROUND(AVG(v.nota_avaliacao), 2) AS nota_media
FROM vendas v
JOIN clientes c ON v.id_cliente = c.id_cliente
GROUP BY v.desconto_pct, tipo_cliente
ORDER BY v.desconto_pct;

-- Faixa de prazo x nota
SELECT CASE
           WHEN prazo_entrega_dias = 0 THEN '00 Loja'
           WHEN prazo_entrega_dias <= 3 THEN '01-03 dias'
           WHEN prazo_entrega_dias <= 5 THEN '04-05 dias'
           WHEN prazo_entrega_dias <= 7 THEN '06-07 dias'
           WHEN prazo_entrega_dias <= 10 THEN '08-10 dias'
           WHEN prazo_entrega_dias <= 15 THEN '11-15 dias'
           ELSE '16+ dias'
       END AS faixa_prazo,
       COUNT(*) AS itens,
       ROUND(AVG(nota_avaliacao), 2) AS nota_media,
       SUM(CASE WHEN nota_avaliacao <= 2 THEN 1 ELSE 0 END) AS notas_ruins
FROM vendas
GROUP BY CASE
           WHEN prazo_entrega_dias = 0 THEN '00 Loja'
           WHEN prazo_entrega_dias <= 3 THEN '01-03 dias'
           WHEN prazo_entrega_dias <= 5 THEN '04-05 dias'
           WHEN prazo_entrega_dias <= 7 THEN '06-07 dias'
           WHEN prazo_entrega_dias <= 10 THEN '08-10 dias'
           WHEN prazo_entrega_dias <= 15 THEN '11-15 dias'
           ELSE '16+ dias'
         END
ORDER BY faixa_prazo;

-- Quanto foi dado de desconto por ano (em R$)
SELECT SUBSTRING(v.data_venda, 1, 4) AS ano,
       ROUND(SUM(v.valor_total), 2) AS faturamento,
       ROUND(SUM(v.quantidade * p.preco_tabela - v.valor_total), 2) AS desconto_rs
FROM vendas v
JOIN produtos p ON v.id_produto = p.id_produto
GROUP BY SUBSTRING(v.data_venda, 1, 4)
ORDER BY ano;


-- =====================================================
-- PERGUNTA 5 - CRESCIMENTO ANO CONTRA ANO
-- (o % de crescimento foi calculado no Python e no Power BI)
-- =====================================================

-- Faturamento por canal e ano
SELECT l.nome,
       SUBSTRING(v.data_venda, 1, 4) AS ano,
       ROUND(SUM(v.valor_total), 2) AS faturamento
FROM vendas v
JOIN lojas l ON v.id_canal = l.id_canal
GROUP BY l.nome, SUBSTRING(v.data_venda, 1, 4)
ORDER BY l.nome, ano;

-- Faturamento por categoria e ano
SELECT p.categoria,
       SUBSTRING(v.data_venda, 1, 4) AS ano,
       ROUND(SUM(v.valor_total), 2) AS faturamento
FROM vendas v
JOIN produtos p ON v.id_produto = p.id_produto
WHERE data_venda >= '2024-01-01' and '25-12-31'
GROUP BY p.categoria, SUBSTRING(v.data_venda, 1, 4)
ORDER BY p.categoria, ano;

-- Clientes ativos e gasto por cliente em cada ano
SELECT SUBSTRING(data_venda, 1, 4) AS ano,
       COUNT(DISTINCT id_cliente) AS clientes_ativos,
       ROUND(SUM(valor_total), 2) AS faturamento,
       ROUND(SUM(valor_total) / COUNT(DISTINCT id_cliente), 2) AS gasto_por_cliente
FROM vendas
GROUP BY SUBSTRING(data_venda, 1, 4)
ORDER BY ano;
