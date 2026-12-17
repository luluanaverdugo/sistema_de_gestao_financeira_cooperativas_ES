"""Testes da inicialização sem acessar o MySQL do usuário."""

import os
from unittest import TestCase
from unittest.mock import MagicMock, patch
import pymysql
from preparar_banco import preparar


@patch.dict(
    os.environ,
    {
        "MYSQL_HOST": "host.docker.internal",
        "MYSQL_PORT": "3306",
        "MYSQL_DATABASE": "contaaki_django",
        "CRIAR_SCHEMA": "1",
    },
)
@patch("preparar_banco.pymysql.connect")
class InicioTest(TestCase):
    def banco(self):
        db = MagicMock()
        db.__enter__.return_value = db
        db.cursor.return_value.__enter__.return_value.fetchone.return_value = (
            "contaaki_django",
        )
        return db

    @patch("time.sleep")
    def test_reconecta(self, sleep, connect):
        connect.side_effect = [pymysql.OperationalError(2003, "offline"), self.banco()]
        preparar()
        self.assertEqual(connect.call_count, 2)
        self.assertEqual(connect.call_args.kwargs["host"], "host.docker.internal")
        self.assertEqual(connect.call_args.kwargs["database"], "contaaki_django")

    def test_senha(self, connect):
        connect.side_effect = pymysql.OperationalError(1045, "segredo")
        with self.assertRaisesRegex(SystemExit, "Acesso negado") as result:
            preparar()
        self.assertNotIn("segredo", str(result.exception))
        self.assertEqual(connect.call_count, 1)

    def test_banco_existente_sem_criacao(self, connect):
        os.environ["CRIAR_SCHEMA"] = "0"
        connect.return_value = self.banco()
        preparar()
        connect.assert_called_once()
        self.assertEqual(connect.call_args.kwargs["port"], 3306)

    def test_cria_somente_se_ausente(self, connect):
        servidor = MagicMock()
        connect.side_effect = [
            pymysql.OperationalError(1049, "missing"),
            servidor,
            self.banco(),
        ]
        preparar()
        cursor = (
            servidor.__enter__.return_value.cursor.return_value.__enter__.return_value
        )
        self.assertIn("CREATE DATABASE IF NOT EXISTS", cursor.execute.call_args.args[0])
