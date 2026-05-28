-- 1. Criei o usuário se ele não existir
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'analista_excel') THEN
        CREATE ROLE analista_excel WITH LOGIN PASSWORD 'Querotrabalho123@@';
    END IF;
END
$$;

--------------simulei tabelas e dados que o cliente passaria caso existisse 
CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nome VARCHAR(100),
    email VARCHAR(100),
    telefone VARCHAR(30),
    cidade VARCHAR(50)
);

CREATE TABLE vendas (
    venda_id SERIAL PRIMARY KEY,
    cliente_id INT REFERENCES clientes(cliente_id),
    data_venda VARCHAR(30), 
    valor_bruto VARCHAR(30), 
    desconto DECIMAL(10, 4), 
    status VARCHAR(30)
);


INSERT INTO clientes (nome, email, telefone, cidade) VALUES  --------------dados sujos para serem tratados
    ('  joão da silva  ', 'JOAO@EMAIL.COM', '(21) 99999-1234', 'rio de janeiro'), 
    ('MARIA OLIVEIRA ', NULL, '11988887777', '  SÃO PAULO  '),                 
    (' Carlos  Souza ', 'carlos.souza@outlook.com', 'NÃO INFORMADO', 'Belo Horizonte'),
    ('ana costa', 'ANA.COSTA@GMAIL.COM', '21-97777-6666', 'Niterói');

INSERT INTO vendas (cliente_id, data_venda, valor_bruto, desconto, status) VALUES
    (1, '2026/05/01', 'R$ 1500,75', 10.1264, 'CONCLUÍDO'),  
    (2, '02-05-2026', '890,00', NULL, 'concluído '),          
    (3, '2026-05-03', 'R$ 0,00', 0.0000, 'pago_com_atraso'),  
    (4, '04/05/2026', NULL, 5.5000, '  CANCELADO ');

-- 5. Permissões de conexão para o analista
GRANT CONNECT ON DATABASE e_commerce_cliente TO analista_excel;
GRANT USAGE ON SCHEMA public TO analista_excel;

-- 6. Criação da VIEW de tratamento (ETL)
CREATE OR REPLACE VIEW vw_geral_vendas_tratadas AS
WITH ClientesTratados AS (
	SELECT 	
		cliente_id, 
		nome AS nome_antigo,
		INITCAP(TRIM(nome)) AS nome_tratado,
		email AS email_antigo,
		CASE
			WHEN email IS NULL THEN 'Email não registrado'
			ELSE LOWER(email)
		END AS email_tratado,
		telefone AS telefone_antigo,
		CASE
			WHEN telefone IS NULL OR REGEXP_REPLACE(telefone, '\D', '', 'g') = '' THEN 'Telefone não informado'
			ELSE REGEXP_REPLACE(
			LPAD(REGEXP_REPLACE(telefone, '\D', '', 'g'), 11, '0'),
			'^(\d{2})(\d{5})(\d{4})$',
			'(\1) \2-\3'   
			) 
			END AS telefone_tratado
	FROM clientes
),		
VendasTratadas AS (
	SELECT 
		venda_id,
		cliente_id,
		data_venda AS data_antiga,
		CASE
			WHEN data_venda LIKE '____/__/__' THEN TO_DATE(data_venda, 'YYYY/MM/DD')
			WHEN data_venda LIKE '__-__-____' THEN TO_DATE(data_venda, 'DD-MM-YYYY')
			ELSE NULL
		END AS data_tratada,
		valor_bruto AS valores_antigos,
		REGEXP_REPLACE(valor_bruto::text, '[^\d]', '', 'g')::DECIMAL(10,2)/100 AS valores_tractados,
		desconto AS descontos_antigos,
		ROUND((REPLACE(REPLACE(desconto::text, '.', ''), ',', '.')::NUMERIC / 10000), 1) AS descontos_tratados,
		UPPER(TRIM(status)) AS status_tratados
	FROM vendas
)
SELECT 
	c.nome_tratado,
	c.email_tratado,
	c.telefone_tratado,
	v.venda_id,
	v.data_tratada,
	v.valores_tractados,
	v.descontos_tratados,
	v.status_tratados
FROM VendasTratadas AS v
JOIN ClientesTratados AS c ON v.cliente_id = c.cliente_id;

-- 7. Liberação final de leitura para a VIEW
GRANT SELECT ON vw_geral_vendas_tratadas TO analista_excel;




