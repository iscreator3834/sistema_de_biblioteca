USE Biblioteca;

-- =======================================================================
-- CARGA INICIAL DE DADOS DE PRODUÇÃO
-- =======================================================================
INSERT INTO Cliente (nome, email, matricula, senha, ativo) VALUES
('Ana Silva', 'ana.silva@email.com', '20260000000001', 'hash_senha_1', TRUE),
('Bruno Costa', 'bruno.costa@email.com', '20260000000002', 'hash_senha_2', TRUE),
('Carla Mendes', 'carla.antigo@email.com', '20260000000003', 'hash_senha_3', TRUE),
('Diego Souza', 'diego.souza@email.com', '20260000000004', 'hash_senha_4', TRUE),
('Elena Rocha', 'elena.rocha@email.com', '20260000000005', 'hash_senha_5', TRUE),
('Usuario Teste QA', 'teste@qa.com', '20260000000006', '123456', TRUE);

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