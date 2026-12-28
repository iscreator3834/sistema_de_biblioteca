USE Biblioteca;

-- =======================================================================
-- CARGA INICIAL DE DADOS DE PRODUÇÃO
-- =======================================================================
INSERT INTO Cliente (nome, matricula, senha, ativo) VALUES
('Ana Silva', '20260000000001', 'hash_senha_1', TRUE),
('Bruno Costa', '20260000000002', 'hash_senha_2', TRUE),
('Carla Mendes', '20260000000003', 'hash_senha_3', TRUE),
('Diego Souza', '20260000000004', 'hash_senha_4', TRUE),
('Elena Rocha', '20260000000005', 'hash_senha_5', TRUE),
('Usuario Teste QA', '20260000000006', '123456', TRUE);

INSERT INTO Cliente_Email (cliente_id, email, principal) VALUES
(1, 'ana.silva@email.com', TRUE),
(2, 'bruno.costa@email.com', TRUE),
(3, 'carla.antigo@email.com', TRUE),
(4, 'diego.souza@email.com', TRUE),
(5, 'elena.rocha@email.com', TRUE),
(6, 'teste@qa.com', TRUE);

INSERT INTO Livro (titulo, autor, quantidade) VALUES
('Dom Casmurro', 'Machado de Assis', 5),
('O Hobbit', 'J. R. R. Tolkien', 3),
('Clean Code', 'Robert C. Martin', 2),
('1984', 'George Orwel', 4), -- Erro de digitação proposital no autor para auditoria
('A Hora da Estrela', 'Clarice Lispector', 6),
('Livro Teste Deletar', 'Autor Teste', 1);

INSERT INTO Emprestimo (cliente_id, livro_id, data_emprestimo, data_devolucao, status, multa_aplicada, status_leitura) VALUES
(1, 1, '2026-09-10', '2026-09-20', 'Devolvido', 0.00, 'Em andamento'),
(1, 3, '2026-09-15', '2026-09-26', 'Ativo', 0.00, 'Em andamento'),
(2, 2, '2026-09-01', '2026-09-10', 'Ativo', 0.00, 'Em andamento'),
(3, 4, '2026-09-05', '2026-09-15', 'Devolvido', 0.00, 'Em andamento'),
(6, 6, '2026-09-20', '2026-09-30', 'Ativo', 0.00, 'Em andamento');

-- =======================================================================
-- Cenário Auditoria e Atualização Cadastral (7 UPDATES)
-- =======================================================================

-- 1. Atualização de e-mail da cliente Carla Mendes (idCliente = 3):
-- mantém o antigo como secundário e cadastra o novo como principal
UPDATE Cliente_Email
SET principal = FALSE
WHERE cliente_id = 3 AND email = 'carla.antigo@email.com';

INSERT INTO Cliente_Email (cliente_id, email, principal)
VALUES (3, 'carla.mendes@novoemail.com', TRUE);

-- 2. Bloqueio temporário do cliente Bruno Costa por atraso (idCliente = 2)
UPDATE Cliente
SET ativo = FALSE
WHERE idCliente = 2;

-- 3. Correção do nome completo de Ana Silva (idCliente = 1)
UPDATE Cliente
SET nome = 'Ana Beatriz Silva'
WHERE idCliente = 1;

-- 4. Correção da grafia do autor do livro '1984' (idLivro = 4)
UPDATE Livro
SET autor = 'George Orwell'
WHERE idLivro = 4;

-- 5. Reposição de estoque do livro 'Clean Code' (idLivro = 3)
UPDATE Livro
SET quantidade = 5
WHERE idLivro = 3;

-- 6. Registro de atraso e multa no empréstimo de Bruno Costa (idEmprestimo = 3)
UPDATE Emprestimo
SET status = 'Atrasado', multa_aplicada = 15.50
WHERE idEmprestimo = 3;

-- 7. Atualização do status de leitura para 'Concluido' no empréstimo já devolvido (idEmprestimo = 1)
UPDATE Emprestimo
SET status_leitura = 'Concluido'
WHERE idEmprestimo = 1;

-- =======================================================================
-- Cenário Limpeza de Registros Inválidos (3 DELETES)
-- =======================================================================

-- 1. Remove primeiro o empréstimo de teste (Tabela Filha)
DELETE FROM Emprestimo
WHERE idEmprestimo = 5;

-- 2. Remove o usuário de teste esquecido em produção (Tabela Pai)
-- Os e-mails vinculados em Cliente_Email são removidos automaticamente via ON DELETE CASCADE
DELETE FROM Cliente
WHERE idCliente = 6;

-- 3. Remove o livro de teste esquecido em produção (Tabela Pai)
DELETE FROM Livro
WHERE idLivro = 6;