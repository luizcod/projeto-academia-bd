DROP DATABASE IF EXISTS academia_db;
CREATE DATABASE academia_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE academia_db;

CREATE TABLE Academia (
    CNPJ_academia CHAR(20)     NOT NULL,
    Nome_academia VARCHAR(100) NOT NULL,
    Rua           VARCHAR(100) NOT NULL,
    Cidade        VARCHAR(100) NOT NULL,
    UF            VARCHAR(3)   NOT NULL,
    PRIMARY KEY (CNPJ_academia)
) ENGINE=InnoDB;

CREATE TABLE Despesas (
    Id_Despesas   INT           NOT NULL AUTO_INCREMENT,
    CNPJ_acade    CHAR(20)      NOT NULL,
    Descricao     VARCHAR(200),
    Categoria     VARCHAR(50)   NOT NULL,
    Valor         DECIMAL(10,2) NOT NULL,
    Data_despesas DATE          NOT NULL,
    PRIMARY KEY (Id_Despesas),
    CONSTRAINT fk_despesas_academia FOREIGN KEY (CNPJ_acade) REFERENCES Academia (CNPJ_academia),
    CONSTRAINT ck_despesas_valor CHECK (Valor > 0)
) ENGINE=InnoDB;

CREATE TABLE Professor (
    CPF_professor     CHAR(20)    NOT NULL,
    Telefone_Professor VARCHAR(20),
    Nome_professor    VARCHAR(50) NOT NULL,
    Horario_trabalho  TIME,
    Especialidade     VARCHAR(30),
    PRIMARY KEY (CPF_professor)
) ENGINE=InnoDB;

CREATE TABLE Telefone_Professor (
    CPF_professor      CHAR(20)    NOT NULL,
    Telefone_Professor VARCHAR(20) NOT NULL,
    PRIMARY KEY (CPF_professor, Telefone_Professor),
    UNIQUE KEY uq_telprof_telefone (Telefone_Professor),
    CONSTRAINT fk_telprof_professor FOREIGN KEY (CPF_professor) REFERENCES Professor (CPF_professor)
) ENGINE=InnoDB;

CREATE TABLE Plano (
    Id_plano   INT           NOT NULL AUTO_INCREMENT,
    CNPJ_acade CHAR(20)      NOT NULL,
    CPF_profe  CHAR(20)      NOT NULL,
    Nome_plano VARCHAR(50)   NOT NULL,
    Preco      DECIMAL(10,2) NOT NULL,
    Duracao    INT           NOT NULL,
    PRIMARY KEY (Id_plano),
    CONSTRAINT fk_plano_academia  FOREIGN KEY (CNPJ_acade) REFERENCES Academia (CNPJ_academia),
    CONSTRAINT fk_plano_professor FOREIGN KEY (CPF_profe)  REFERENCES Professor (CPF_professor),
    CONSTRAINT ck_plano_preco   CHECK (Preco > 0),
    CONSTRAINT ck_plano_duracao CHECK (Duracao > 0)
) ENGINE=InnoDB;

CREATE TABLE Zelador (
    CPF_zelador      CHAR(20)    NOT NULL,
    CNPJ_acade       CHAR(20)    NOT NULL,
    Telefone_Zelador VARCHAR(20),
    Nome_zelador     VARCHAR(50) NOT NULL,
    Turno            VARCHAR(50),
    PRIMARY KEY (CPF_zelador),
    CONSTRAINT fk_zelador_academia FOREIGN KEY (CNPJ_acade) REFERENCES Academia (CNPJ_academia),
    CONSTRAINT ck_zelador_turno CHECK (Turno IN ('Manha','Tarde','Noite'))
) ENGINE=InnoDB;

CREATE TABLE Telefone_Zelador (
    CPF_zelador      CHAR(20)    NOT NULL,
    Telefone_Zelador VARCHAR(20) NOT NULL,
    PRIMARY KEY (CPF_zelador, Telefone_Zelador),
    UNIQUE KEY uq_telzel_telefone (Telefone_Zelador),
    CONSTRAINT fk_telzel_zelador FOREIGN KEY (CPF_zelador) REFERENCES Zelador (CPF_zelador)
) ENGINE=InnoDB;

CREATE TABLE Fornecedor (
    CNPJ_fornecedor     CHAR(20)     NOT NULL,
    Telefone_fornecedor VARCHAR(20),
    Nome_fornecedor     VARCHAR(100) NOT NULL,
    Cidade              VARCHAR(50),
    UF                  VARCHAR(3),
    Rua                 VARCHAR(20),
    PRIMARY KEY (CNPJ_fornecedor)
) ENGINE=InnoDB;

CREATE TABLE Telefone_fornecedor (
    CNPJ_fornecedor     CHAR(20)    NOT NULL,
    Telefone_fornecedor VARCHAR(20) NOT NULL,
    PRIMARY KEY (CNPJ_fornecedor, Telefone_fornecedor),
    UNIQUE KEY uq_telforn_telefone (Telefone_fornecedor),
    CONSTRAINT fk_telforn_fornecedor FOREIGN KEY (CNPJ_fornecedor) REFERENCES Fornecedor (CNPJ_fornecedor)
) ENGINE=InnoDB;

CREATE TABLE Produtos (
    Id_Produto    INT           NOT NULL AUTO_INCREMENT,
    CNPJ_acade    CHAR(20)      NOT NULL,
    CNPJ_for      CHAR(20)      NOT NULL,
    Nome_produto  VARCHAR(50)   NOT NULL,
    Tipo_produto  VARCHAR(50),
    Preco_produto DECIMAL(10,2) NOT NULL,
    Quantidade    INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (Id_Produto),
    CONSTRAINT fk_produtos_academia   FOREIGN KEY (CNPJ_acade) REFERENCES Academia (CNPJ_academia),
    CONSTRAINT fk_produtos_fornecedor FOREIGN KEY (CNPJ_for)   REFERENCES Fornecedor (CNPJ_fornecedor),
    CONSTRAINT ck_produtos_preco CHECK (Preco_produto > 0),
    CONSTRAINT ck_produtos_qtd   CHECK (Quantidade >= 0)
) ENGINE=InnoDB;

CREATE TABLE Aluno (
    CPF_aluno       CHAR(20)    NOT NULL,
    Telefone_Aluno  VARCHAR(20),
    E_mail_aluno    VARCHAR(20),
    Nome_aluno      VARCHAR(50) NOT NULL,
    Data_nascimento DATE,
    Cidade          VARCHAR(50),
    UF              VARCHAR(3),
    Rua             VARCHAR(50),
    Foto_aluno      MEDIUMBLOB,
    PRIMARY KEY (CPF_aluno)
) ENGINE=InnoDB;

CREATE TABLE Telefone_Aluno (
    CPF_aluno      CHAR(20)    NOT NULL,
    Telefone_Aluno VARCHAR(20) NOT NULL,
    PRIMARY KEY (CPF_aluno, Telefone_Aluno),
    UNIQUE KEY uq_telaluno_telefone (Telefone_Aluno),
    CONSTRAINT fk_telaluno_aluno FOREIGN KEY (CPF_aluno) REFERENCES Aluno (CPF_aluno)
) ENGINE=InnoDB;

CREATE TABLE E_mail_aluno (
    CPF_aluno    CHAR(20)    NOT NULL,
    E_mail_aluno VARCHAR(20) NOT NULL,
    PRIMARY KEY (CPF_aluno, E_mail_aluno),
    UNIQUE KEY uq_email_aluno (E_mail_aluno),
    CONSTRAINT fk_emailaluno_aluno FOREIGN KEY (CPF_aluno) REFERENCES Aluno (CPF_aluno)
) ENGINE=InnoDB;

CREATE TABLE Matricula (
    Id_matricula       INT         NOT NULL AUTO_INCREMENT,
    Id_plano           INT         NOT NULL,
    CPF_al             CHAR(20)    NOT NULL,
    Status_Mensalidade VARCHAR(50) NOT NULL DEFAULT 'Em dia',
    Frequencia         VARCHAR(50) DEFAULT '0',
    PRIMARY KEY (Id_matricula),
    UNIQUE KEY uq_matricula_aluno (CPF_al),
    CONSTRAINT fk_matricula_plano FOREIGN KEY (Id_plano) REFERENCES Plano (Id_plano),
    CONSTRAINT fk_matricula_aluno FOREIGN KEY (CPF_al)   REFERENCES Aluno (CPF_aluno),
    CONSTRAINT ck_matricula_status CHECK (Status_Mensalidade IN ('Em dia','Atrasada','Pendente'))
) ENGINE=InnoDB;

CREATE TABLE Treino (
    Id_treino           INT          NOT NULL AUTO_INCREMENT,
    Id_matricula        INT          NOT NULL,
    Descricao           VARCHAR(100),
    Tipos_de_atividades VARCHAR(50)  NOT NULL,
    Nrs_atividades      INT,
    PRIMARY KEY (Id_treino),
    CONSTRAINT fk_treino_matricula FOREIGN KEY (Id_matricula) REFERENCES Matricula (Id_matricula),
    CONSTRAINT ck_treino_nr CHECK (Nrs_atividades > 0)
) ENGINE=InnoDB;

CREATE TABLE Equipamento (
    Id_equipamentos INT          NOT NULL AUTO_INCREMENT,
    Status_atual    VARCHAR(100) NOT NULL DEFAULT 'Ativo',
    Tipo            VARCHAR(100),
    Marca           VARCHAR(50),
    Data_Aquisicao  DATE,
    PRIMARY KEY (Id_equipamentos),
    CONSTRAINT ck_equipamento_status CHECK (Status_atual IN ('Ativo','Manutencao','Inativo'))
) ENGINE=InnoDB;

CREATE TABLE Treino_equipamento (
    Id_treino      INT NOT NULL,
    Id_equipamento INT NOT NULL,
    PRIMARY KEY (Id_treino, Id_equipamento),
    CONSTRAINT fk_te_treino      FOREIGN KEY (Id_treino)      REFERENCES Treino (Id_treino),
    CONSTRAINT fk_te_equipamento FOREIGN KEY (Id_equipamento) REFERENCES Equipamento (Id_equipamentos)
) ENGINE=InnoDB;

CREATE TABLE Tecnico (
    CPF_tecnico      CHAR(20)    NOT NULL,
    Telefone_tecnico VARCHAR(20),
    Nome_tecnico     VARCHAR(50) NOT NULL,
    Especialidade    VARCHAR(50),
    PRIMARY KEY (CPF_tecnico)
) ENGINE=InnoDB;

CREATE TABLE Telefone_tecnico (
    CPF_tecnico      CHAR(20)    NOT NULL,
    Telefone_tecnico VARCHAR(20) NOT NULL,
    PRIMARY KEY (CPF_tecnico, Telefone_tecnico),
    UNIQUE KEY uq_teltec_telefone (Telefone_tecnico),
    CONSTRAINT fk_teltec_tecnico FOREIGN KEY (CPF_tecnico) REFERENCES Tecnico (CPF_tecnico)
) ENGINE=InnoDB;

CREATE TABLE equipamento_tecnico (
    Id_equipamento INT      NOT NULL,
    CPF_tecnico    CHAR(20) NOT NULL,
    PRIMARY KEY (Id_equipamento, CPF_tecnico),
    CONSTRAINT fk_et_equipamento FOREIGN KEY (Id_equipamento) REFERENCES Equipamento (Id_equipamentos),
    CONSTRAINT fk_et_tecnico     FOREIGN KEY (CPF_tecnico)    REFERENCES Tecnico (CPF_tecnico)
) ENGINE=InnoDB;

ALTER TABLE Professor
    ADD CONSTRAINT fk_professor_telefone FOREIGN KEY (Telefone_Professor)
        REFERENCES Telefone_Professor (Telefone_Professor) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE Zelador
    ADD CONSTRAINT fk_zelador_telefone FOREIGN KEY (Telefone_Zelador)
        REFERENCES Telefone_Zelador (Telefone_Zelador) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE Fornecedor
    ADD CONSTRAINT fk_fornecedor_telefone FOREIGN KEY (Telefone_fornecedor)
        REFERENCES Telefone_fornecedor (Telefone_fornecedor) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE Aluno
    ADD CONSTRAINT fk_aluno_telefone FOREIGN KEY (Telefone_Aluno)
        REFERENCES Telefone_Aluno (Telefone_Aluno) ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_aluno_email FOREIGN KEY (E_mail_aluno)
        REFERENCES E_mail_aluno (E_mail_aluno) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE Tecnico
    ADD CONSTRAINT fk_tecnico_telefone FOREIGN KEY (Telefone_tecnico)
        REFERENCES Telefone_tecnico (Telefone_tecnico) ON DELETE SET NULL ON UPDATE CASCADE;

INSERT INTO Academia (CNPJ_academia, Nome_academia, Rua, Cidade, UF) VALUES
('12345678000190', 'Academia Central Fit', 'SQS 308 Bloco A', 'Brasília', 'DF');

INSERT INTO Despesas (CNPJ_acade, Descricao, Categoria, Valor, Data_despesas) VALUES
('12345678000190', 'Conta de luz de outubro', 'Energia', 2450.0, '2026-10-05'),
('12345678000190', 'Conta de água de outubro', 'Água', 680.5, '2026-10-06'),
('12345678000190', 'Aluguel do imóvel', 'Aluguel', 8500.0, '2026-10-10'),
('12345678000190', 'Produtos de limpeza', 'Limpeza', 420.0, '2026-10-12'),
('12345678000190', 'Reparo de esteira', 'Manutenção', 950.0, '2026-10-15'),
('12345678000190', 'Plano de internet', 'Internet', 220.0, '2026-10-15'),
('12345678000190', 'Anúncios em redes sociais', 'Marketing', 1200.0, '2026-10-18'),
('12345678000190', 'Folha de pagamento', 'Salários', 18000.0, '2026-10-30'),
('12345678000190', 'Compra de halteres', 'Equipamentos', 3200.0, '2026-10-20'),
('12345678000190', 'Impostos mensais', 'Impostos', 1750.0, '2026-10-25');

INSERT INTO Professor (CPF_professor, Nome_professor, Horario_trabalho, Especialidade) VALUES
('20000000001', 'Rafael Martins', '06:00:00', 'Hipertrofia'),
('20000000002', 'Juliana Rocha', '12:00:00', 'Emagrecimento'),
('20000000003', 'Bruno Carvalho', '18:00:00', 'Funcional'),
('20000000004', 'Camila Duarte', '06:00:00', 'Reabilitação'),
('20000000005', 'Diego Fernandes', '12:00:00', 'Powerlifting'),
('20000000006', 'Larissa Mendes', '18:00:00', 'Pilates'),
('20000000007', 'Thiago Araújo', '06:00:00', 'Crossfit'),
('20000000008', 'Renata Silva', '12:00:00', 'Condicionamento'),
('20000000009', 'Gustavo Pinto', '18:00:00', 'Hipertrofia'),
('20000000010', 'Aline Batista', '06:00:00', 'Alongamento');

INSERT INTO Telefone_Professor (CPF_professor, Telefone_Professor) VALUES
('20000000001', '(61) 99100-0001'),
('20000000002', '(61) 99100-0002'),
('20000000003', '(61) 99100-0003'),
('20000000004', '(61) 99100-0004'),
('20000000005', '(61) 99100-0005'),
('20000000006', '(61) 99100-0006'),
('20000000007', '(61) 99100-0007'),
('20000000008', '(61) 99100-0008'),
('20000000009', '(61) 99100-0009'),
('20000000010', '(61) 99100-0010');

INSERT INTO Plano (CNPJ_acade, CPF_profe, Nome_plano, Preco, Duracao) VALUES
('12345678000190', '20000000001', 'Mensal', 120.0, 1),
('12345678000190', '20000000003', 'Trimestral', 330.0, 3),
('12345678000190', '20000000004', 'Semestral', 600.0, 6),
('12345678000190', '20000000005', 'Anual', 1000.0, 12),
('12345678000190', '20000000006', 'Estudante', 90.0, 1),
('12345678000190', '20000000007', 'Casal', 210.0, 1),
('12345678000190', '20000000008', 'Família', 350.0, 1),
('12345678000190', '20000000009', 'Premium', 180.0, 1),
('12345678000190', '20000000010', 'Diurno', 100.0, 1),
('12345678000190', '20000000001', 'Noturno', 110.0, 1);

INSERT INTO Zelador (CPF_zelador, CNPJ_acade, Nome_zelador, Turno) VALUES
('10000000001', '12345678000190', 'José Almeida', 'Manha'),
('10000000002', '12345678000190', 'Maria Souza', 'Tarde'),
('10000000003', '12345678000190', 'Carlos Pereira', 'Noite'),
('10000000004', '12345678000190', 'Ana Lima', 'Manha'),
('10000000005', '12345678000190', 'Paulo Ribeiro', 'Tarde'),
('10000000006', '12345678000190', 'Fernanda Costa', 'Noite'),
('10000000007', '12345678000190', 'Roberto Nunes', 'Manha'),
('10000000008', '12345678000190', 'Luciana Barros', 'Tarde'),
('10000000009', '12345678000190', 'Marcos Teixeira', 'Noite'),
('10000000010', '12345678000190', 'Patrícia Gomes', 'Manha');

INSERT INTO Telefone_Zelador (CPF_zelador, Telefone_Zelador) VALUES
('10000000001', '(61) 99400-0001'),
('10000000002', '(61) 99400-0002'),
('10000000003', '(61) 99400-0003'),
('10000000004', '(61) 99400-0004'),
('10000000005', '(61) 99400-0005'),
('10000000006', '(61) 99400-0006'),
('10000000007', '(61) 99400-0007'),
('10000000008', '(61) 99400-0008'),
('10000000009', '(61) 99400-0009'),
('10000000010', '(61) 99400-0010');

INSERT INTO Fornecedor (CNPJ_fornecedor, Nome_fornecedor, Cidade, UF, Rua) VALUES
('11000000000101', 'Max Suplementos Ltda', 'Brasília', 'DF', 'SIA Trecho 3 Lote 10'),
('11000000000202', 'Goiás Nutrition', 'Goiânia', 'GO', 'Av. Anhanguera 1500'),
('11000000000303', 'Paulista Fit Atacado', 'São Paulo', 'SP', 'R. da Consolação 800'),
('11000000000404', 'Minas Sport Acessórios', 'Belo Horizonte', 'MG', 'Av. Afonso Pena 2000'),
('11000000000505', 'Carioca Treino Ltda', 'Rio de Janeiro', 'RJ', 'Rua do Catete 120'),
('11000000000606', 'Sul Vestuário Esportivo', 'Curitiba', 'PR', 'R. XV Novembro 300'),
('11000000000707', 'Bahia Têxtil Fitness', 'Salvador', 'BA', 'Av. T. Neves 900'),
('11000000000808', 'Alimentos Saudáveis DF', 'Brasília', 'DF', 'SCS Quadra 6 Bl B'),
('11000000000909', 'Anápolis Suplementos', 'Anápolis', 'GO', 'R. Rio Branco 45'),
('11000000001010', 'Triângulo Fitness', 'Uberlândia', 'MG', 'Av. João Naves 700');

INSERT INTO Telefone_fornecedor (CNPJ_fornecedor, Telefone_fornecedor) VALUES
('11000000000101', '(61) 3333-0001'),
('11000000000101', '(61) 99333-0001'),
('11000000000202', '(62) 3333-0002'),
('11000000000303', '(11) 3333-0003'),
('11000000000404', '(31) 3333-0004'),
('11000000000505', '(21) 3333-0005'),
('11000000000606', '(41) 3333-0006'),
('11000000000707', '(71) 3333-0007'),
('11000000000808', '(61) 3333-0008'),
('11000000000909', '(62) 3333-0009'),
('11000000001010', '(34) 3333-0010');

INSERT INTO Produtos (CNPJ_acade, CNPJ_for, Nome_produto, Tipo_produto, Preco_produto, Quantidade) VALUES
('12345678000190', '11000000000101', 'Whey Protein 900g', 'Suplemento', 149.9, 40),
('12345678000190', '11000000000202', 'Creatina 300g', 'Suplemento', 109.9, 35),
('12345678000190', '11000000000303', 'BCAA 120 cápsulas', 'Suplemento', 79.9, 50),
('12345678000190', '11000000000404', 'Garrafa Térmica 1L', 'Acessório', 59.9, 80),
('12345678000190', '11000000000505', 'Luva de Treino', 'Acessório', 44.9, 60),
('12345678000190', '11000000000606', 'Camiseta Dry Fit', 'Vestuário', 79.9, 100),
('12345678000190', '11000000000707', 'Toalha de Academia', 'Acessório', 34.9, 120),
('12345678000190', '11000000000808', 'Barra Proteica', 'Alimento', 12.0, 300),
('12345678000190', '11000000000909', 'Pré-treino 300g', 'Suplemento', 129.9, 25),
('12345678000190', '11000000001010', 'Cinto de Musculação', 'Acessório', 149.9, 15);

INSERT INTO Aluno (CPF_aluno, Nome_aluno, Data_nascimento, Cidade, UF, Rua) VALUES
('30000000001', 'Sara Oliveira', '2002-03-14', 'Brasília', 'DF', 'QNN 10 Casa 5'),
('30000000002', 'Thomas Ferreira', '2001-07-22', 'Brasília', 'DF', 'QI 15 Lote 3'),
('30000000003', 'Arthur Santos', '2000-11-02', 'Brasília', 'DF', 'SQN 205 Bloco C'),
('30000000004', 'Beatriz Moreira', '1998-05-30', 'Brasília', 'DF', 'SQS 112 Bloco F'),
('30000000005', 'Felipe Cardoso', '1995-01-18', 'Taguatinga', 'DF', 'QNA 20 Casa 12'),
('30000000006', 'Gabriela Alves', '2003-09-09', 'Brasília', 'DF', 'SQN 310 Bloco A'),
('30000000007', 'Henrique Lopes', '1992-12-25', 'Ceilândia', 'DF', 'QNM 8 Conjunto B'),
('30000000008', 'Isabela Ramos', '1999-04-03', 'Brasília', 'DF', 'SQS 405 Bloco D'),
('30000000009', 'João Vieira', '1990-08-17', 'Águas Claras', 'DF', 'Rua 25 Norte 10'),
('30000000010', 'Karina Melo', '2004-02-11', 'Brasília', 'DF', 'SQN 114 Bloco B'),
('30000000011', 'Leonardo Dias', '1997-06-27', 'Brasília', 'DF', 'SQS 207 Bloco G'),
('30000000012', 'Mariana Freitas', '1996-10-05', 'Sobradinho', 'DF', 'Quadra 5 Casa 20');

INSERT INTO Telefone_Aluno (CPF_aluno, Telefone_Aluno) VALUES
('30000000001', '(61) 98200-0001'),
('30000000002', '(61) 98200-0002'),
('30000000003', '(61) 98200-0003'),
('30000000004', '(61) 98200-0004'),
('30000000005', '(61) 98200-0005'),
('30000000006', '(61) 98200-0006'),
('30000000007', '(61) 98200-0007'),
('30000000008', '(61) 98200-0008'),
('30000000009', '(61) 98200-0009'),
('30000000010', '(61) 98200-0010'),
('30000000011', '(61) 98200-0011'),
('30000000012', '(61) 98200-0012'),
('30000000001', '(61) 3200-0001');

INSERT INTO E_mail_aluno (CPF_aluno, E_mail_aluno) VALUES
('30000000001', 'sara@email.com'),
('30000000002', 'thomas@email.com'),
('30000000003', 'arthur@email.com'),
('30000000004', 'beatriz@email.com'),
('30000000005', 'felipe@email.com'),
('30000000006', 'gabriela@email.com'),
('30000000007', 'henrique@email.com'),
('30000000008', 'isabela@email.com'),
('30000000009', 'joao@email.com'),
('30000000010', 'karina@email.com'),
('30000000011', 'leonardo@email.com'),
('30000000012', 'mariana@email.com');

INSERT INTO Matricula (Id_plano, CPF_al, Status_Mensalidade, Frequencia) VALUES
(1, '30000000001', 'Em dia', '12'),
(2, '30000000002', 'Em dia', '20'),
(1, '30000000003', 'Atrasada', '8'),
(4, '30000000004', 'Em dia', '15'),
(3, '30000000005', 'Em dia', '25'),
(5, '30000000006', 'Pendente', '5'),
(8, '30000000007', 'Em dia', '18'),
(6, '30000000008', 'Em dia', '10'),
(4, '30000000009', 'Em dia', '30'),
(5, '30000000010', 'Atrasada', '3'),
(10, '30000000011', 'Em dia', '22'),
(7, '30000000012', 'Em dia', '14');

INSERT INTO Treino (Id_matricula, Descricao, Tipos_de_atividades, Nrs_atividades) VALUES
(1, 'Supino reto com barra', 'Musculação', 1),
(1, 'Agachamento livre', 'Musculação', 2),
(2, 'Levantamento terra', 'Musculação', 3),
(4, 'Rosca direta', 'Musculação', 4),
(5, 'Corrida na esteira', 'Cardio', 5),
(6, 'Bicicleta ergométrica', 'Cardio', 6),
(7, 'Leg press 45 graus', 'Musculação', 7),
(9, 'Puxada alta na polia', 'Musculação', 8),
(11, 'Remada na máquina', 'Funcional', 9),
(12, 'Simulador de escada', 'Cardio', 10);

INSERT INTO Equipamento (Status_atual, Tipo, Marca, Data_Aquisicao) VALUES
('Ativo', 'Esteira', 'Movement', '2022-03-10'),
('Ativo', 'Estação de musculação', 'Technogym', '2021-07-15'),
('Ativo', 'Bicicleta ergométrica', 'Life Fitness', '2023-01-20'),
('Manutencao', 'Esteira', 'Movement', '2022-09-05'),
('Ativo', 'Polia e cabos', 'Technogym', '2020-11-30'),
('Ativo', 'Máquina de peso', 'Kikos', '2023-05-12'),
('Inativo', 'Esteira', 'Movement', '2021-02-18'),
('Ativo', 'Simulador de escada', 'Life Fitness', '2024-04-08'),
('Ativo', 'Elíptico', 'Technogym', '2022-12-01'),
('Ativo', 'Leg press', 'Kikos', '2024-08-22');

INSERT INTO Treino_equipamento (Id_treino, Id_equipamento) VALUES
(1, 2),
(2, 2),
(3, 5),
(4, 6),
(5, 1),
(5, 9),
(6, 3),
(7, 10),
(8, 5),
(9, 6),
(10, 8);

INSERT INTO Tecnico (CPF_tecnico, Nome_tecnico, Especialidade) VALUES
('40000000001', 'Anderson Pacheco', 'Esteiras'),
('40000000002', 'Cláudio Moura', 'Máquinas de peso'),
('40000000003', 'Eduardo Santana', 'Bicicletas'),
('40000000004', 'Fábio Nogueira', 'Elétrica'),
('40000000005', 'Gilberto Rezende', 'Polias e cabos'),
('40000000006', 'Hugo Barbosa', 'Máquinas de peso'),
('40000000007', 'Igor Cunha', 'Esteiras'),
('40000000008', 'Jair Monteiro', 'Elípticos'),
('40000000009', 'Kleber Assis', 'Geral'),
('40000000010', 'Leandro Prado', 'Geral');

INSERT INTO Telefone_tecnico (CPF_tecnico, Telefone_tecnico) VALUES
('40000000001', '(61) 99300-0001'),
('40000000002', '(61) 99300-0002'),
('40000000003', '(61) 99300-0003'),
('40000000004', '(61) 99300-0004'),
('40000000005', '(61) 99300-0005'),
('40000000006', '(61) 99300-0006'),
('40000000007', '(61) 99300-0007'),
('40000000008', '(61) 99300-0008'),
('40000000009', '(61) 99300-0009'),
('40000000010', '(61) 99300-0010');

INSERT INTO equipamento_tecnico (Id_equipamento, CPF_tecnico) VALUES
(1, '40000000001'),
(2, '40000000002'),
(3, '40000000003'),
(4, '40000000004'),
(5, '40000000005'),
(6, '40000000006'),
(7, '40000000007'),
(8, '40000000008'),
(9, '40000000009'),
(10, '40000000010'),
(4, '40000000009');

SET SQL_SAFE_UPDATES = 0;

UPDATE Professor p
   SET p.Telefone_Professor = (SELECT MIN(t.Telefone_Professor) FROM Telefone_Professor t WHERE t.CPF_professor = p.CPF_professor);

UPDATE Zelador z
   SET z.Telefone_Zelador = (SELECT MIN(t.Telefone_Zelador) FROM Telefone_Zelador t WHERE t.CPF_zelador = z.CPF_zelador);

UPDATE Fornecedor f
   SET f.Telefone_fornecedor = (SELECT MIN(t.Telefone_fornecedor) FROM Telefone_fornecedor t WHERE t.CNPJ_fornecedor = f.CNPJ_fornecedor);

UPDATE Aluno a
   SET a.Telefone_Aluno = (SELECT MIN(t.Telefone_Aluno) FROM Telefone_Aluno t WHERE t.CPF_aluno = a.CPF_aluno),
       a.E_mail_aluno   = (SELECT MIN(e.E_mail_aluno) FROM E_mail_aluno e WHERE e.CPF_aluno = a.CPF_aluno);

UPDATE Tecnico t
   SET t.Telefone_tecnico = (SELECT MIN(x.Telefone_tecnico) FROM Telefone_tecnico x WHERE x.CPF_tecnico = t.CPF_tecnico);

UPDATE Aluno SET Foto_aluno = UNHEX('89504E470D0A1A0A0000000D4948445200000010000000100802000000909168360000001A4944415478DA633C6163C3400A606220118C6A18D5307434000006580160487294B00000000049454E44AE426082') WHERE CPF_aluno = '30000000001';
UPDATE Aluno SET Foto_aluno = UNHEX('89504E470D0A1A0A0000000D4948445200000010000000100802000000909168360000001A4944415478DA63B4A938C1400A606220118C6A18D53074340000BC88019C1FD526030000000049454E44AE426082') WHERE CPF_aluno = '30000000002';
UPDATE Aluno SET Foto_aluno = UNHEX('89504E470D0A1A0A0000000D4948445200000010000000100802000000909168360000001A4944415478DA63B45915C5400A606220118C6A18D5307434000005AE0160225B592E0000000049454E44AE426082') WHERE CPF_aluno = '30000000004';

SET SQL_SAFE_UPDATES = 1;

CREATE VIEW vw_alunos_ativos AS
SELECT a.CPF_aluno,
       a.Nome_aluno,
       m.Id_matricula,
       p.Nome_plano,
       p.Preco,
       p.Duracao AS Duracao_meses,
       m.Status_Mensalidade,
       m.Frequencia
FROM Aluno a
JOIN Matricula m ON m.CPF_al = a.CPF_aluno
JOIN Plano p     ON p.Id_plano = m.Id_plano
WHERE m.Status_Mensalidade = 'Em dia';

CREATE VIEW vw_treinos_equipamentos AS
SELECT t.Id_treino,
       a.Nome_aluno,
       t.Descricao,
       t.Tipos_de_atividades,
       e.Tipo AS Equipamento,
       e.Marca,
       e.Status_atual
FROM Treino t
JOIN Matricula m           ON m.Id_matricula = t.Id_matricula
JOIN Aluno a               ON a.CPF_aluno = m.CPF_al
JOIN Treino_equipamento te ON te.Id_treino = t.Id_treino
JOIN Equipamento e         ON e.Id_equipamentos = te.Id_equipamento;

DELIMITER $$

CREATE PROCEDURE sp_renovar_matricula(IN p_id_matricula INT, IN p_id_plano INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Matricula WHERE Id_matricula = p_id_matricula) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Matricula nao encontrada';
    END IF;
    IF p_id_plano IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM Plano WHERE Id_plano = p_id_plano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Plano nao encontrado';
    END IF;
    UPDATE Matricula
       SET Status_Mensalidade = 'Em dia',
           Id_plano = COALESCE(p_id_plano, Id_plano)
     WHERE Id_matricula = p_id_matricula;
END$$

CREATE PROCEDURE sp_matricular_aluno(IN p_cpf_aluno CHAR(20), IN p_id_plano INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Aluno WHERE CPF_aluno = p_cpf_aluno) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Aluno nao encontrado';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Plano WHERE Id_plano = p_id_plano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Plano nao encontrado';
    END IF;
    IF EXISTS (SELECT 1 FROM Matricula WHERE CPF_al = p_cpf_aluno) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Aluno ja possui matricula';
    END IF;
    INSERT INTO Matricula (Id_plano, CPF_al, Status_Mensalidade, Frequencia)
    VALUES (p_id_plano, p_cpf_aluno, 'Em dia', '0');
    SELECT LAST_INSERT_ID() AS Id_matricula;
END$$

CREATE TRIGGER trg_treino_bloqueia_atrasada
BEFORE INSERT ON Treino
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(50);
    SELECT Status_Mensalidade INTO v_status
      FROM Matricula
     WHERE Id_matricula = NEW.Id_matricula;
    IF v_status = 'Atrasada' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mensalidade atrasada: treino bloqueado';
    END IF;
END$$

CREATE TRIGGER trg_treino_equipamento_somente_ativo
BEFORE INSERT ON Treino_equipamento
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(100);
    SELECT Status_atual INTO v_status
      FROM Equipamento
     WHERE Id_equipamentos = NEW.Id_equipamento;
    IF v_status <> 'Ativo' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Equipamento nao esta ativo';
    END IF;
END$$

DELIMITER ;
