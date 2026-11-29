USE academia_db;

SELECT CPF_professor, Telefone_Professor FROM Professor;
SELECT CPF_aluno, Telefone_Aluno, E_mail_aluno FROM Aluno;
SELECT CNPJ_fornecedor, Telefone_fornecedor FROM Fornecedor;

SELECT * FROM vw_alunos_ativos;
SELECT * FROM vw_treinos_equipamentos;

SELECT CPF_aluno, Nome_aluno, LENGTH(Foto_aluno) AS bytes FROM Aluno WHERE Foto_aluno IS NOT NULL;

INSERT INTO Treino (Id_matricula, Descricao, Tipos_de_atividades, Nrs_atividades)
VALUES (3, 'Supino', 'Musculação', 1);

INSERT INTO Treino (Id_matricula, Descricao, Tipos_de_atividades, Nrs_atividades)
VALUES (2, 'Remada curvada', 'Musculação', 11);

INSERT INTO Treino_equipamento (Id_treino, Id_equipamento) VALUES (1, 4);

SELECT Id_matricula, Status_Mensalidade, Id_plano FROM Matricula WHERE Id_matricula = 3;
CALL sp_renovar_matricula(3, NULL);
SELECT Id_matricula, Status_Mensalidade, Id_plano FROM Matricula WHERE Id_matricula = 3;

INSERT INTO Treino (Id_matricula, Descricao, Tipos_de_atividades, Nrs_atividades)
VALUES (3, 'Supino', 'Musculação', 1);

CALL sp_renovar_matricula(999, NULL);
CALL sp_matricular_aluno('30000000001', 1);

INSERT INTO Aluno (CPF_aluno, Nome_aluno) VALUES ('30000000013', 'Aluno Teste');
CALL sp_matricular_aluno('30000000013', 2);
SELECT * FROM Matricula WHERE CPF_al = '30000000013';

DELETE FROM Professor WHERE CPF_professor = '20000000002';

START TRANSACTION;
DELETE FROM Telefone_Professor WHERE CPF_professor = '20000000002';
SELECT CPF_professor, Telefone_Professor FROM Professor WHERE CPF_professor = '20000000002';
ROLLBACK;
