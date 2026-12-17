"""Confere o servidor e o schema antes de executar as migrações."""

import os
import re
import sys
import time
from pathlib import Path

import pymysql
from dotenv import load_dotenv


def conectar(nome, opcoes):
    try:
        return pymysql.connect(database=nome, **opcoes)
    except pymysql.MySQLError as exc:
        if exc.args[0] != 1049 or os.getenv("CRIAR_SCHEMA") != "1":
            raise
    # Conexão sem schema somente quando o MySQL confirmou que ele não existe.
    with pymysql.connect(**opcoes) as servidor, servidor.cursor() as cursor:
        cursor.execute(
            f"CREATE DATABASE IF NOT EXISTS `{nome}` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
        )
    return pymysql.connect(database=nome, **opcoes)


def preparar():
    load_dotenv(Path(__file__).parent / ".env", interpolate=False)
    nome = os.getenv("MYSQL_DATABASE", "contaaki_django")
    if not re.fullmatch(r"[A-Za-z0-9_]{1,64}", nome):
        sys.exit("MYSQL_DATABASE inválido.")
    host = os.getenv("MYSQL_HOST", "localhost")
    try:
        porta = int(os.getenv("MYSQL_PORT", "3306"))
        if not 1 <= porta <= 65535:
            raise ValueError
    except ValueError:
        sys.exit("MYSQL_PORT deve estar entre 1 e 65535.")
    opcoes = dict(
        host=host,
        port=porta,
        user=os.getenv("MYSQL_USER", "root"),
        password=os.getenv("MYSQL_PASSWORD", ""),
        charset="utf8mb4",
        connect_timeout=5,
    )
    destino = f"{host}:{porta} / {nome}"
    for tentativa in range(1, 7):
        try:
            with conectar(nome, opcoes) as db, db.cursor() as cursor:
                cursor.execute("SELECT DATABASE()")
                if cursor.fetchone()[0] != nome:
                    sys.exit("O banco selecionado diverge de MYSQL_DATABASE.")
            print(f"MySQL confirmado em {destino}. Iniciando migrações.")
            return
        except pymysql.MySQLError as exc:
            codigo = exc.args[0]
            if codigo in (2002, 2003, 2005, 2006, 2013) and tentativa < 6:
                print(
                    f"MySQL {codigo} em {destino}. Tentativa {tentativa}/6. Aguardando 3 segundos."
                )
                time.sleep(3)
                continue
            causa = {
                1045: "Acesso negado. Confira MYSQL_USER, MYSQL_PASSWORD e o acesso TCP dessa conta em backend/.env.",
                1044: "A conta não tem permissão para acessar ou criar o banco.",
                1049: "Banco ausente. Confira MYSQL_DATABASE e CRIAR_SCHEMA.",
                1130: "O MySQL recusou a origem da conexão. Consulte a seção de rede do README.",
                1698: "Acesso negado. Confira se a conta permite autenticação via TCP.",
                2003: "Servidor inacessível. Confira o serviço MySQL, a porta e a rede do Docker Desktop.",
                2005: "Host não encontrado. Confira o Docker Desktop e MYSQL_HOST.",
            }.get(codigo, "Confira as configurações e os logs do servidor MySQL.")
            sys.exit(f"MySQL {codigo} em {destino}. {causa}")


if __name__ == "__main__":
    preparar()
