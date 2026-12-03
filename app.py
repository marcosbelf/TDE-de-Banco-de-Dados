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
