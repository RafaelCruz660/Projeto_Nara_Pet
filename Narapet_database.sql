CREATE DATABASE IF NOT EXISTS narapet
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  use narapet;
  CREATE TABLE IF NOT EXISTS lojas (
    id_canal INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    PRIMARY KEY (id_canal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS clientes (
    id_cliente INT NOT NULL,
    tipo_cliente VARCHAR(150) NOT NULL,
    cidade VARCHAR(150) NOT NULL,
    bairro VARCHAR(150) NOT NULL,
    data_cadastro DATE,
    PRIMARY KEY (id_cliente)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS produtos (
    id_produto INT NOT NULL,
    nome_produto VARCHAR(150) NOT NULL,
    categoria VARCHAR(150) NOT NULL,
    marca VARCHAR(150) NOT NULL,
    especie VARCHAR(150) NOT NULL,
    preco_tabela DECIMAL(8,2),
    PRIMARY KEY (id_produto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

 
 CREATE TABLE IF NOT EXISTS vendas (
    id_venda INT NOT NULL,
	  data_venda DATE,
	id_produto INT NOT NULL,
    id_cliente INT NOT NULL,
    id_canal INT NOT NULL,
    quantidade INT, 
    desconto_pcT DECIMAL(8,2),
    valor_total DECIMAL(8,2),
    prazo_entrega_dias INT,
    nota_avaliacao DECIMAL(8,2),
    FOREIGN KEY (id_produto)
    REferences produtos (id_produto),
    FOREIGN KEY (id_cliente)
    REFERENCES clientes (id_cliente),
    FOREIGN KEY (id_canal)
    REFERENCES lojas (id_canal)  
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
 
SET GLOBAL local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/narapet_dim_canal.csv'
INTO TABLE lojas
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINEs
(id_canal, nome);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/narapet_dim_cliente.csv'
INTO TABLE clientes
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_cliente, tipo_cliente, cidade, bairro, data_cadastro);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/narapet_dim_produto.csv'
INTO TABLE produtos
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_produto, nome_produto, categoria, marca, especie, preco_tabela);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/narapet_fato_vendas.csv'
INTO TABLE vendas
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_venda,data_venda,id_produto,id_cliente,id_canal,quantidade,desconto_pct,valor_total,prazo_entrega_dias,nota_avaliacao);

SELECT * from lojas;

SELECT id_produto, SUM(valor_total) AS valor_total
FROM vendas
GROUP BY id_produto;

SELECT id_produto, valor_total, data_venda FROM vendas
WHERE data_venda >= '2024-01-01'
AND data_venda <= '2024-01-31'

