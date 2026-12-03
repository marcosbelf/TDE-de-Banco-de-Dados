# Sistema de Controle de Vendas e Estoque (TDE - Banco de Dados Avançado)
Aluno: Marcos Henrique Belfort Leite

Projeto desenvolvido para a 1ª Avaliação do 2º Ciclo (TDE) da disciplina de Banco de Dados Avançado, integrando um banco de dados MySQL com um backend em Python.

## Recursos implementados

- **Restrições de Integridade:** `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE`, `DEFAULT` e `CHECK`.
- **Consultas Avançadas e Otimização:** `INNER JOIN`, `LEFT OUTER JOIN`, `GROUP BY`, `HAVING`, `CREATE INDEX`, `EXPLAIN`, `ANALYZE TABLE` e `OPTIMIZE TABLE`.
- **Views:** `vw_clientes_publico` (oculta o CPF) e `vw_relatorio_vendas` (consolida vendas, clientes e produtos).
- **Funções e Procedimentos:** `fn_aplicar_desconto` (10% de desconto a partir de R$ 300) e `sp_registrar_venda`.
- **Triggers:** `trg_verifica_estoque` (`BEFORE INSERT`), `trg_baixa_estoque` (`AFTER INSERT`) e `trg_auditoria_preco` (`AFTER UPDATE`).
- **Transações:** controle com `START TRANSACTION`, `SAVEPOINT`, `ROLLBACK` e `COMMIT`.
- **Backend Python:** conexão via `mysql-connector-python` com consultas parametrizadas (`%s`) contra SQL Injection.

## Como executar

1. Execute o script `banco.sql` no MySQL.
2. Instale o conector: `pip install mysql-connector-python`
3. Configure usuário e senha na função `conectar()` do `app.py`.
4. Rode com `python app.py`.
