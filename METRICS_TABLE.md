# Tabela Métrica

| Métrica            | Definição de Negócio                           | Fórmula (SQL Semântica)                                                                 | Agregação  | Grão          | Observações |
|--------------------|-----------------------------------------------|-----------------------------------------------------------------------------------------|------------|---------------|-------------|
| Receita Bruta      | Valor total antes de descontos.               | `SUM(qtde * preco_unitario)`                                                            | SUM        | Item da venda | Base para receita líquida. |
| Desconto           | Valor de desconto aplicado no item.           | `SUM(desconto_valor)`                                                                   | SUM        | Item da venda | Promoção/cupom/negociação. |
| Receita Líquida    | Receita após descontos.                       | `SUM(qtde * preco_unitario - desconto_valor)`                                           | SUM        | Item da venda | Ajustar política de impostos/frete conforme negócio. |
| Custo Total        | Custo do item vendido.                        | `SUM(qtde * custo_unitario)`                                                            | SUM        | Item da venda | Usar custo vigente (compatível com SCD2). |
| Margem Bruta       | Receita líquida menos custo.                  | `SUM((qtde * preco_unitario - desconto_valor) - (qtde * custo_unitario))`               | SUM        | Item da venda | Para `% Margem` dividir por Receita Líquida. |
| % Margem Bruta     | Percentual sobre a receita líquida.           | `SUM((qtde*preco_unitario - desconto_valor) - (qtde*custo_unitario)) / SUM(qtde*preco_unitario - desconto_valor)` | CALCULATED | Item da venda | Evitar divisão por zero. |
| Ticket Médio       | Receita por pedido.                           | `SUM(qtde*preco_unitario - desconto_valor) / COUNT(DISTINCT numero_pedido)`             | CALCULATED | Pedido        | Útil por canal/loja e período. |
| Itens por Pedido   | Média de itens por pedido.                    | `SUM(qtde) / COUNT(DISTINCT numero_pedido)`                                             | CALCULATED | Pedido        | Acompanhar carrinho médio. |
| Impostos           | Valor total de impostos.                      | `SUM(impostos_valor)`                                                                   | SUM        | Item da venda | Analisar por UF/país. |
| Frete              | Valor de frete alocado ao item.               | `SUM(frete_valor)`                                                                      | SUM        | Item da venda | Se frete por pedido, distribuir pró-rata. |
