-- Receita e margem por mês e categoria
SELECT
  t.ano,
  t.mes,
  t.mes_nome,
  p.categoria,
  SUM(f.qtde * f.preco_unitario - f.desconto_valor) AS receita_liquida,
  SUM((f.qtde * f.preco_unitario - f.desconto_valor) - (f.qtde * f.custo_unitario)) AS margem_bruta
FROM fato_vendas f
JOIN dim_tempo t   ON f.sk_tempo = t.sk_tempo
JOIN dim_produto p ON f.sk_produto = p.sk_produto
GROUP BY 1,2,3,4
ORDER BY t.ano, t.mes, p.categoria;

-- Top 10 produtos por receita no último trimestre
SELECT
  p.nome_produto,
  SUM(f.qtde * f.preco_unitario - f.desconto_valor) AS receita_liquida
FROM fato_vendas f
JOIN dim_tempo t   ON f.sk_tempo = t.sk_tempo
JOIN dim_produto p ON f.sk_produto = p.sk_produto
WHERE (t.ano = YEAR(CURDATE()) AND t.trimestre = QUARTER(CURDATE()))
   OR (t.ano = YEAR(CURDATE())-1 AND t.trimestre = 4 AND QUARTER(CURDATE())=1)
GROUP BY p.nome_produto
ORDER BY receita_liquida DESC
LIMIT 10;

-- Ticket médio por loja
SELECT
  l.nome_loja,
  SUM(f.qtde * f.preco_unitario - f.desconto_valor) / COUNT(DISTINCT f.numero_pedido) AS ticket_medio
FROM fato_vendas f
JOIN dim_loja l ON f.sk_loja = l.sk_loja
GROUP BY l.nome_loja
ORDER BY ticket_medio DESC;
