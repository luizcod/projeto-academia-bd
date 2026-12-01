from db import get_connection

class AcademiaDAO:
    # ================= CRUD DE ALUNO (COM BINÁRIO) =================
    @staticmethod
    def listar_alunos(filtro_nome=""):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        sql = """
            SELECT CPF_aluno, Nome_aluno, Data_nascimento, Cidade, UF, Rua,
                   Telefone_Aluno, E_mail_aluno, Foto_aluno
            FROM Aluno
            WHERE Nome_aluno LIKE %s OR CPF_aluno LIKE %s
            ORDER BY Nome_aluno
        """
        termo = f"%{filtro_nome}%"
        cursor.execute(sql, (termo, termo))
        resultados = cursor.fetchall()
        cursor.close()
        conn.close()
        return resultados

    @staticmethod
    def inserir_aluno(cpf, nome, data_nasc, cidade, uf, rua, telefone, email, foto_bytes):
        conn = get_connection()
        cursor = conn.cursor()
        try:
            cursor.execute("""
                INSERT INTO Aluno (CPF_aluno, Nome_aluno, Data_nascimento, Cidade, UF, Rua, Foto_aluno)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, (cpf, nome, data_nasc, cidade, uf, rua, foto_bytes))

            if telefone:
                cursor.execute("INSERT INTO Telefone_Aluno (CPF_aluno, Telefone_Aluno) VALUES (%s, %s)", (cpf, telefone))
                cursor.execute("UPDATE Aluno SET Telefone_Aluno = %s WHERE CPF_aluno = %s", (telefone, cpf))

            if email:
                cursor.execute("INSERT INTO E_mail_aluno (CPF_aluno, E_mail_aluno) VALUES (%s, %s)", (cpf, email))
                cursor.execute("UPDATE Aluno SET E_mail_aluno = %s WHERE CPF_aluno = %s", (email, cpf))

            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @staticmethod
    def atualizar_aluno(cpf, nome, cidade, uf, rua, foto_bytes=None):
        conn = get_connection()
        cursor = conn.cursor()
        try:
            if foto_bytes is not None:
                cursor.execute("""
                    UPDATE Aluno
                    SET Nome_aluno = %s, Cidade = %s, UF = %s, Rua = %s, Foto_aluno = %s
                    WHERE CPF_aluno = %s
                """, (nome, cidade, uf, rua, foto_bytes, cpf))
            else:
                cursor.execute("""
                    UPDATE Aluno
                    SET Nome_aluno = %s, Cidade = %s, UF = %s, Rua = %s
                    WHERE CPF_aluno = %s
                """, (nome, cidade, uf, rua, cpf))
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @staticmethod
    def deletar_aluno(cpf):
        conn = get_connection()
        cursor = conn.cursor()
        try:
            cursor.execute("UPDATE Aluno SET Telefone_Aluno = NULL, E_mail_aluno = NULL WHERE CPF_aluno = %s", (cpf,))
            cursor.execute("DELETE FROM Telefone_Aluno WHERE CPF_aluno = %s", (cpf,))
            cursor.execute("DELETE FROM E_mail_aluno WHERE CPF_aluno = %s", (cpf,))
            cursor.execute("""
                DELETE te FROM Treino_equipamento te
                JOIN Treino t ON te.Id_treino = t.Id_treino
                JOIN Matricula m ON t.Id_matricula = m.Id_matricula
                WHERE m.CPF_al = %s
            """, (cpf,))
            cursor.execute("""
                DELETE t FROM Treino t
                JOIN Matricula m ON t.Id_matricula = m.Id_matricula
                WHERE m.CPF_al = %s
            """, (cpf,))
            cursor.execute("DELETE FROM Matricula WHERE CPF_al = %s", (cpf,))
            cursor.execute("DELETE FROM Aluno WHERE CPF_aluno = %s", (cpf,))
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    # ================= TABELAS RELACIONADAS & PROCEDURES =================
    @staticmethod
    def listar_planos():
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT Id_plano, Nome_plano, Preco, Duracao FROM Plano")
        res = cursor.fetchall()
        cursor.close()
        conn.close()
        return res

    @staticmethod
    def listar_matriculas():
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("""
            SELECT m.Id_matricula, a.CPF_aluno, a.Nome_aluno, p.Nome_plano,
                   m.Status_Mensalidade, m.Frequencia
            FROM Matricula m
            JOIN Aluno a ON m.CPF_al = a.CPF_aluno
            JOIN Plano p ON m.Id_plano = p.Id_plano
            ORDER BY m.Id_matricula
        """)
        res = cursor.fetchall()
        cursor.close()
        conn.close()
        return res

    @staticmethod
    def chamar_sp_matricular_aluno(cpf_aluno, id_plano):
        conn = get_connection()
        cursor = conn.cursor()
        try:
            cursor.callproc("sp_matricular_aluno", (cpf_aluno, id_plano))
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    @staticmethod
    def chamar_sp_renovar_matricula(id_matricula, id_plano):
        conn = get_connection()
        cursor = conn.cursor()
        try:
            cursor.callproc("sp_renovar_matricula", (id_matricula, id_plano))
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()

    # ================= VIEWS =================
    @staticmethod
    def consultar_view(nome_view):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        if nome_view not in ("vw_alunos_ativos", "vw_treinos_equipamentos"):
            raise ValueError("View inválida")
        cursor.execute(f"SELECT * FROM {nome_view}")
        res = cursor.fetchall()
        cursor.close()
        conn.close()
        return res

    # ================= TESTE DAS TRIGGERS =================
    @staticmethod
    def listar_equipamentos():
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT Id_equipamentos, Tipo, Marca, Status_atual FROM Equipamento")
        res = cursor.fetchall()
        cursor.close()
        conn.close()
        return res

    @staticmethod
    def inserir_treino_com_equipamento(id_matricula, descricao, tipo_atividade, nr_atividades, id_equipamento):
        conn = get_connection()
        cursor = conn.cursor()
        try:
            cursor.execute("""
                INSERT INTO Treino (Id_matricula, Descricao, Tipos_de_atividades, Nrs_atividades)
                VALUES (%s, %s, %s, %s)
            """, (id_matricula, descricao, tipo_atividade, nr_atividades))
            id_treino = cursor.lastrowid

            cursor.execute("""
                INSERT INTO Treino_equipamento (Id_treino, Id_equipamento)
                VALUES (%s, %s)
            """, (id_treino, id_equipamento))

            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()