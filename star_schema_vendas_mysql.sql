
-- =============================================================
-- Star Schema de Vendas (MySQL)
-- Autor: M365 Copilot (para Manoel Messias de Oliveira Gomes)
-- Data de geração: 2026-03-04 22:52:12
-- Observação: ajuste nomes de schema, tipos e tamanhos conforme seu ambiente.
-- =============================================================

-- == Preparação do schema
SET NAMES utf8mb4;
SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

CREATE DATABASE IF NOT EXISTS dw_vendas CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dw_vendas;

-- == Drop (opcional)
DROP TABLE IF EXISTS fato_vendas;
DROP TABLE IF EXISTS dim_promocao;
DROP TABLE IF EXISTS dim_vendedor;
DROP TABLE IF EXISTS dim_loja;
DROP TABLE IF EXISTS dim_cliente;
DROP TABLE IF EXISTS dim_produto;
DROP TABLE IF EXISTS dim_hora;
DROP TABLE IF EXISTS dim_tempo;

-- =============================================================
--  DIMENSÕES
-- =============================================================

-- Dimensão Tempo (Calendário Civil)
CREATE TABLE dim_tempo (
  sk_tempo INT PRIMARY KEY AUTO_INCREMENT,
  data DATE NOT NULL,
  ano INT NOT NULL,
  semestre TINYINT NOT NULL,
  trimestre TINYINT NOT NULL,
  mes INT NOT NULL,
  mes_nome VARCHAR(20) NOT NULL,
  dia INT NOT NULL,
  dia_semana INT NOT NULL,            -- 1=Domingo, 7=Sábado (ajuste conforme necessidade)
  dia_semana_nome VARCHAR(20) NOT NULL,
  eh_fim_de_semana TINYINT NOT NULL DEFAULT 0,
  ano_mes CHAR(7) NOT NULL            -- 'YYYY-MM'
) ENGINE=InnoDB;

CREATE UNIQUE INDEX ux_dim_tempo_data ON dim_tempo (data);

-- Dimensão Hora (granularidade minuto; segundo = 0)
CREATE TABLE dim_hora (
  sk_hora INT PRIMARY KEY AUTO_INCREMENT,
  hora TINYINT NOT NULL,       -- 0-23
  minuto TINYINT NOT NULL,     -- 0-59
  segundo TINYINT NOT NULL,    -- normalmente 0 nesta carga de exemplo
  faixa_hora VARCHAR(20) NOT NULL -- 'madrugada', 'manhã', 'tarde', 'noite'
) ENGINE=InnoDB;

CREATE UNIQUE INDEX ux_dim_hora_full ON dim_hora (hora, minuto, segundo);

-- Dimensão Produto (SCD2)
CREATE TABLE dim_produto (
  sk_produto INT PRIMARY KEY AUTO_INCREMENT,
  nk_produto VARCHAR(50) NOT NULL,
  nome_produto VARCHAR(200) NOT NULL,
  categoria VARCHAR(100),
  subcategoria VARCHAR(100),
  marca VARCHAR(100),
  unidade_medida VARCHAR(20),
  preco_lista DECIMAL(18,2),
  dt_inicio_vigencia DATE NOT NULL,
  dt_fim_vigencia DATE,
  registro_ativo TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE INDEX ix_dim_produto_nk ON dim_produto (nk_produto, registro_ativo);
CREATE INDEX ix_dim_produto_vigencia ON dim_produto (nk_produto, dt_inicio_vigencia, dt_fim_vigencia);

-- Dimensão Cliente (SCD2)
CREATE TABLE dim_cliente (
  sk_cliente INT PRIMARY KEY AUTO_INCREMENT,
  nk_cliente VARCHAR(50) NOT NULL,
  nome_cliente VARCHAR(200) NOT NULL,
  tipo_cliente VARCHAR(50), -- PF/PJ/Segmento
  documento VARCHAR(30),
  email VARCHAR(200),
  telefone VARCHAR(50),
  cidade VARCHAR(100),
  estado VARCHAR(50),
  pais VARCHAR(100),
  cep VARCHAR(20),
  dt_inicio_vigencia DATE NOT NULL,
  dt_fim_vigencia DATE,
  registro_ativo TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE INDEX ix_dim_cliente_nk ON dim_cliente (nk_cliente, registro_ativo);
CREATE INDEX ix_dim_cliente_vigencia ON dim_cliente (nk_cliente, dt_inicio_vigencia, dt_fim_vigencia);

-- Dimensão Loja/Canal (SCD2)
CREATE TABLE dim_loja (
  sk_loja INT PRIMARY KEY AUTO_INCREMENT,
  nk_loja VARCHAR(50) NOT NULL,
  nome_loja VARCHAR(200) NOT NULL,
  tipo_canal VARCHAR(50),  -- loja física, e-commerce, marketplace, etc.
  cidade VARCHAR(100),
  estado VARCHAR(50),
  pais VARCHAR(100),
  dt_inicio_vigencia DATE NOT NULL,
  dt_fim_vigencia DATE,
  registro_ativo TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE INDEX ix_dim_loja_nk ON dim_loja (nk_loja, registro_ativo);
CREATE INDEX ix_dim_loja_vigencia ON dim_loja (nk_loja, dt_inicio_vigencia, dt_fim_vigencia);

-- Dimensão Vendedor (SCD2)
CREATE TABLE dim_vendedor (
  sk_vendedor INT PRIMARY KEY AUTO_INCREMENT,
  nk_vendedor VARCHAR(50) NOT NULL,
  nome_vendedor VARCHAR(200) NOT NULL,
  equipe VARCHAR(100),
  gestor VARCHAR(200),
  dt_admissao DATE,
  dt_inicio_vigencia DATE NOT NULL,
  dt_fim_vigencia DATE,
  registro_ativo TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE INDEX ix_dim_vendedor_nk ON dim_vendedor (nk_vendedor, registro_ativo);
CREATE INDEX ix_dim_vendedor_vigencia ON dim_vendedor (nk_vendedor, dt_inicio_vigencia, dt_fim_vigencia);

-- Dimensão Promoção (SCD1 ou SCD2 dependendo do uso; aqui mantemos simples)
CREATE TABLE dim_promocao (
  sk_promocao INT PRIMARY KEY AUTO_INCREMENT,
  nk_promocao VARCHAR(50) NOT NULL,
  nome_promocao VARCHAR(200),
  tipo_promocao VARCHAR(100),     -- cupom, desconto %, bundle, preço fixo
  desconto_pct DECIMAL(9,4),
  desconto_valor DECIMAL(18,2),
  dt_inicio DATE,
  dt_fim DATE,
  ativo TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE INDEX ix_dim_promocao_nk ON dim_promocao (nk_promocao);

-- =============================================================
--  FATO PRINCIPAL
-- =============================================================

CREATE TABLE fato_vendas (
  sk_fato BIGINT PRIMARY KEY AUTO_INCREMENT,
  numero_pedido VARCHAR(60) NOT NULL,      -- dimensão degenerada
  item_numero INT NOT NULL,
  data_venda DATE NOT NULL,
  sk_tempo INT NOT NULL,
  sk_hora INT NOT NULL,
  sk_produto INT NOT NULL,
  sk_cliente INT NOT NULL,
  sk_loja INT NOT NULL,
  sk_vendedor INT,
  sk_promocao INT,
  qtde DECIMAL(18,3) NOT NULL,
  preco_unitario DECIMAL(18,4) NOT NULL,
  desconto_valor DECIMAL(18,4) NOT NULL DEFAULT 0,
  custo_unitario DECIMAL(18,4) NOT NULL DEFAULT 0,
  impostos_valor DECIMAL(18,4) NOT NULL DEFAULT 0,
  frete_valor DECIMAL(18,4) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_fv_tempo    FOREIGN KEY (sk_tempo)   REFERENCES dim_tempo(sk_tempo),
  CONSTRAINT fk_fv_hora     FOREIGN KEY (sk_hora)    REFERENCES dim_hora(sk_hora),
  CONSTRAINT fk_fv_produto  FOREIGN KEY (sk_produto) REFERENCES dim_produto(sk_produto),
  CONSTRAINT fk_fv_cliente  FOREIGN KEY (sk_cliente) REFERENCES dim_cliente(sk_cliente),
  CONSTRAINT fk_fv_loja     FOREIGN KEY (sk_loja)    REFERENCES dim_loja(sk_loja),
  CONSTRAINT fk_fv_vendedor FOREIGN KEY (sk_vendedor) REFERENCES dim_vendedor(sk_vendedor),
  CONSTRAINT fk_fv_promocao FOREIGN KEY (sk_promocao) REFERENCES dim_promocao(sk_promocao)
) ENGINE=InnoDB;

CREATE INDEX ix_fv_chaves ON fato_vendas (sk_tempo, sk_loja, sk_produto, sk_cliente);
CREATE INDEX ix_fv_pedido ON fato_vendas (numero_pedido, item_numero);

-- =============================================================
--  PROCEDURES DE CARGA DE DIMENSÕES (EXEMPLO)
-- =============================================================

DELIMITER $$
CREATE PROCEDURE sp_popula_dim_tempo(IN p_data_inicio DATE, IN p_data_fim DATE)
BEGIN
  DECLARE d DATE;
  SET d = p_data_inicio;
  WHILE d <= p_data_fim DO
    INSERT INTO dim_tempo (
      data, ano, semestre, trimestre, mes, mes_nome, dia, dia_semana, dia_semana_nome, eh_fim_de_semana, ano_mes
    )
    VALUES (
      d,
      YEAR(d),
      IF(MONTH(d) <= 6, 1, 2),
      QUARTER(d),
      MONTH(d),
      ELT(MONTH(d), 'janeiro','fevereiro','março','abril','maio','junho','julho','agosto','setembro','outubro','novembro','dezembro'),
      DAY(d),
      DAYOFWEEK(d),
      ELT(DAYOFWEEK(d), 'domingo','segunda','terça','quarta','quinta','sexta','sábado'),
      IF(DAYOFWEEK(d) IN (1,7), 1, 0),
      DATE_FORMAT(d, '%Y-%m')
    );
    SET d = DATE_ADD(d, INTERVAL 1 DAY);
  END WHILE;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_popula_dim_hora()
BEGIN
  DECLARE h INT DEFAULT 0;
  DECLARE m INT;
  WHILE h < 24 DO
    SET m = 0;
    WHILE m < 60 DO
      INSERT INTO dim_hora (hora, minuto, segundo, faixa_hora)
      VALUES (
        h, m, 0,
        CASE
          WHEN h BETWEEN 5 AND 11 THEN 'manhã'
          WHEN h BETWEEN 12 AND 17 THEN 'tarde'
          WHEN h BETWEEN 18 AND 22 THEN 'noite'
          ELSE 'madrugada'
        END
      );
      SET m = m + 1;
    END WHILE;
    SET h = h + 1;
  END WHILE;
END$$
DELIMITER ;

-- =============================================================
--  VIEW DE MÉTRICAS DERIVADAS (EXEMPLO)
-- =============================================================

CREATE OR REPLACE VIEW vw_fato_vendas_metricas AS
SELECT
  f.*, 
  (f.qtde * f.preco_unitario) AS receita_bruta,
  (f.qtde * f.preco_unitario - f.desconto_valor) AS receita_liquida,
  (f.qtde * f.custo_unitario) AS custo_total,
  (f.qtde * f.preco_unitario - f.desconto_valor) - (f.qtde * f.custo_unitario) AS margem_bruta
FROM fato_vendas f;

-- =============================================================
--  TEMPLATE: CARGA DA FATO A PARTIR DE STAGING (EXEMPLO)
--  Supondo staging_itens_venda com colunas:
--  numero_pedido, item_numero, data_venda, hora_venda (HH:MM:SS),
--  nk_produto, nk_cliente, nk_loja, nk_vendedor, nk_promocao,
--  qtde, preco_unitario, desconto_valor, custo_unitario, impostos_valor, frete_valor
-- =============================================================

-- CREATE TABLE staging_itens_venda (...); -- (crie conforme sua origem)

-- Exemplo de inserção (ajuste nomes e datas conforme a sua origem/negócio)
/*
INSERT INTO fato_vendas (
  numero_pedido, item_numero, data_venda,
  sk_tempo, sk_hora, sk_produto, sk_cliente, sk_loja, sk_vendedor, sk_promocao,
  qtde, preco_unitario, desconto_valor, custo_unitario, impostos_valor, frete_valor
)
SELECT
  s.numero_pedido,
  s.item_numero,
  s.data_venda,
  t.sk_tempo,
  h.sk_hora,
  p.sk_produto,
  c.sk_cliente,
  l.sk_loja,
  v.sk_vendedor,
  pr.sk_promocao,
  s.qtde,
  s.preco_unitario,
  s.desconto_valor,
  s.custo_unitario,
  s.impostos_valor,
  s.frete_valor
FROM staging_itens_venda s
JOIN dim_tempo t ON t.data = s.data_venda
JOIN dim_hora h ON h.hora = HOUR(s.hora_venda) AND h.minuto = MINUTE(s.hora_venda) AND h.segundo = 0
JOIN dim_produto p ON p.nk_produto = s.nk_produto
  AND s.data_venda BETWEEN p.dt_inicio_vigencia AND COALESCE(p.dt_fim_vigencia, '9999-12-31')
JOIN dim_cliente c ON c.nk_cliente = s.nk_cliente
  AND s.data_venda BETWEEN c.dt_inicio_vigencia AND COALESCE(c.dt_fim_vigencia, '9999-12-31')
JOIN dim_loja l ON l.nk_loja = s.nk_loja
  AND s.data_venda BETWEEN l.dt_inicio_vigencia AND COALESCE(l.dt_fim_vigencia, '9999-12-31')
LEFT JOIN dim_vendedor v ON v.nk_vendedor = s.nk_vendedor
  AND s.data_venda BETWEEN v.dt_inicio_vigencia AND COALESCE(v.dt_fim_vigencia, '9999-12-31')
LEFT JOIN dim_promocao pr ON pr.nk_promocao = s.nk_promocao;
*/

-- =============================================================
--  REABILITA CHECAGENS
-- =============================================================
SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;

-- =============================================================
--  COMO USAR RÁPIDO (copie e rode estes comandos):
--  USE dw_vendas;
--  CALL sp_popula_dim_tempo('2020-01-01','2030-12-31');
--  CALL sp_popula_dim_hora();
--  SELECT COUNT(*) FROM dim_tempo; -- deve retornar ~4018 (10 anos)
--  SELECT COUNT(*) FROM dim_hora;  -- deve retornar 1440
-- =============================================================
