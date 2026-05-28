# Pipeline de Dados: ETL de Vendas e Relatório Automatizado (PostgreSQL -> Excel)

Este projeto simula um cenário real de engenharia e análise de dados, onde dados brutos de vendas foram extraídos de um sistema transacional, limpos via banco de dados e conectados diretamente ao Excel de forma automatizada e segura.

## 🛠️ Tecnologias Utilizadas
* **Banco de Dados:** PostgreSQL
* **Interface do Banco:** DBeaver
* **Conectividade:** Driver ODBC (PostgreSQL Unicode x64)
* **Consumo e Visualização:** Microsoft Excel / Power Query

## 🏗️ Estrutura do Repositório
* `/sql`: Contém os scripts de criação do banco, inserção de dados sujos e a lógica da View de tratamento.
* `/excel`: Contém a planilha final conectada que consome os dados automaticamente.

## ⚙️ Arquitetura do Projeto

### 1. Camada de Dados (PostgreSQL)
Criação do banco de dados relacional simulando um e-commerce, estruturado com tabelas de clientes e vendas vinculadas por chaves estrangeiras.

### 2. Tratamento de Dados (Camada de View)
Desenvolvimento da View `vw_geral_vendas_tratadas`. Toda a inteligência de ETL (Extract, Transform, Load) foi feita direto no banco para garantir performance. A lógica trata:
* Nomes de clientes com espaços extras e letras despadronizadas (`TRIM`, `INITCAP`).
* Padronização de e-mails para letras minúsculas.
* Máscaras de formatação para telefones.
* Tratamento de valores nulos e cálculo automático de valores líquidos de venda.

### 3. Segurança e Governança (Políticas de Menor Privilégio)
Para proteger o banco de produção, foi criado um usuário restrito chamado `analista_excel`. Esse usuário possui permissão única e exclusiva de leitura (`SELECT`) apenas na View de dados tratados, impedindo alterações, exclusões acidentais ou acesso a dados sensíveis por parte do usuário final.

### 4. Consumo e Automação (Excel & ODBC)
Configuração de uma conexão externa no Excel via driver ODBC apontando para a View restrita. A planilha foi configurada com o gatilho automático de atualização: **sempre que o usuário abre o arquivo ou clica em "Atualizar Tudo", o Excel dispara a consulta de forma invisível e atualiza o relatório com dados limpos em tempo real.**