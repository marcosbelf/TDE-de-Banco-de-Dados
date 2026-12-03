Python
import mysql.connector
from mysql.connector import Error

def conectar():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="",
        database="loja_perifericos"
    )

def listar_produtos():
    conn = conectar()
    cursor = conn.cursor()
    cursor.execute("SELECT id_produto, nome, preco, estoque FROM produtos")
    print("\n--- PRODUTOS DISPONÍVEIS ---")
    for linha in cursor.fetchall():
        print(f"ID: {linha[0]} | {linha[1]} | R$ {linha[2]:.2f} | Estoque: {linha[3]}")
    cursor.close()
    conn.close()

def ver_relatorio_vendas():
    conn = conectar()
    cursor = conn.cursor()
    cursor.execute("SELECT id_venda, cliente, produto, quantidade, valor_total FROM vw_relatorio_vendas")
    print("\n--- RELATÓRIO DE VENDAS (VIEW) ---")
    for v in cursor.fetchall():
        print(f"Venda #{v[0]} | Cliente: {v[1]} | Produto: {v[2]} | Qtd: {v[3]} | Total: R$ {v[4]:.2f}")
    cursor.close()
    conn.close()

def registrar_nova_venda(id_cliente, id_produto, qtd):
    conn = conectar()
    cursor = conn.cursor()
    try:
        conn.start_transaction()
        args = [id_cliente, id_produto, qtd, 0]
        resultado = cursor.callproc("sp_registrar_venda", args)
        conn.commit()
        print(f"\nVenda registrada com sucesso! Valor final: R$ {resultado[3]:.2f}")
    except Error as e:
        conn.rollback()
        print(f"\nErro ao registrar venda (transação desfeita): {e}")
    finally:
        cursor.close()
        conn.close()

def atualizar_preco_produto(id_produto, novo_preco):
    conn = conectar()
    cursor = conn.cursor()
    try:
        sql = "UPDATE produtos SET preco = %s WHERE id_produto = %s"
        cursor.execute(sql, (novo_preco, id_produto))
        conn.commit()
        print("\nPreço atualizado! A trigger gravou o histórico na tabela de log.")
    except Error as e:
        conn.rollback()
        print(f"\nErro ao atualizar preço: {e}")
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    while True:
        print("\n=== SISTEMA LOJA DE PERIFÉRICOS ===")
        print("1 - Listar produtos")
        print("2 - Registrar venda")
        print("3 - Ver relatório de vendas")
        print("4 - Alterar preço de produto")
        print("0 - Sair")

        opcao = input("Escolha uma opção: ")

        if opcao == "1":
            listar_produtos()
        elif opcao == "2":
            id_c = int(input("ID do cliente: "))
            id_p = int(input("ID do produto: "))
            qtd = int(input("Quantidade: "))
            registrar_nova_venda(id_c, id_p, qtd)
        elif opcao == "3":
            ver_relatorio_vendas()
        elif opcao == "4":
            id_p = int(input("ID do produto: "))
            preco = float(input("Novo preço: "))
            atualizar_preco_produto(id_p, preco)
        elif opcao == "0":
            break
        else:
            print("Opção inválida.")
