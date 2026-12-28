USE Biblioteca;

-- =======================================================================
-- ETAPA 2 - PARTE A: INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- =======================================================================

-- Investigação 1: Localizar clientes para atualização cadastral/status (Ana, Bruno e Carla)
SELECT
    c.idCliente,
    c.nome,
    GROUP_CONCAT(ce.email ORDER BY ce.principal DESC, ce.idEmail SEPARATOR ', ') AS emails,
    c.ativo
FROM Cliente c
LEFT JOIN Cliente_Email ce ON c.idCliente = ce.cliente_id
WHERE c.idCliente IN (1, 2, 3)
GROUP BY c.idCliente, c.nome, c.ativo;

-- Investigação 2: Localizar livros com erro de grafia no autor ou estoque baixo
SELECT idLivro, titulo, autor, quantidade
FROM Livro
WHERE autor LIKE '%Orwel%' OR quantidade <= 2;

-- Investigação 3: Localizar empréstimos atrasados ou sem status_leitura atualizado
SELECT idEmprestimo, cliente_id, livro_id, data_devolucao, status, multa_aplicada, status_leitura
FROM Emprestimo
WHERE (status = 'Ativo' AND data_devolucao < '2026-09-20')
   OR (status = 'Devolvido' AND status_leitura = 'Em andamento');

-- =======================================================================
-- ETAPA 2 - PARTE B: INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- =======================================================================

-- Investigação de registros de teste em Cliente e Livro
SELECT
    c.idCliente,
    c.nome,
    GROUP_CONCAT(ce.email SEPARATOR ', ') AS emails
FROM Cliente c
LEFT JOIN Cliente_Email ce ON c.idCliente = ce.cliente_id
WHERE c.nome LIKE '%Teste%'
GROUP BY c.idCliente, c.nome;

SELECT idLivro, titulo
FROM Livro
WHERE titulo LIKE '%Teste%';

-- Verificação de dependências (Chaves Estrangeiras) na tabela filha Emprestimo
SELECT idEmprestimo, cliente_id, livro_id, status
FROM Emprestimo
WHERE cliente_id = 6 OR livro_id = 6;

-- =======================================================================
-- ETAPA 3: RELATÓRIOS GERENCIAIS E ANÁLISES CRUZADAS
-- =======================================================================

-- 3.1. Relatório de Cruzamento Completo (INNER JOIN + ORDER BY)
SELECT
    c.nome AS leitor,
    l.titulo AS livro,
    e.data_emprestimo,
    e.data_devolucao,
    e.status,
    e.multa_aplicada
FROM Emprestimo e
INNER JOIN Cliente c ON e.cliente_id = c.idCliente
INNER JOIN Livro l ON e.livro_id = l.idLivro
ORDER BY e.data_emprestimo DESC, e.multa_aplicada DESC;

-- 3.2. Relatório de Ociosidade ou Pendências (LEFT JOIN + WHERE ... IS NULL)
SELECT
    c.idCliente,
    c.nome AS leitor_inativo,
    GROUP_CONCAT(ce.email ORDER BY ce.principal DESC, ce.idEmail SEPARATOR ', ') AS emails,
    l.titulo AS ultimo_livro
FROM Cliente c
LEFT JOIN Cliente_Email ce ON c.idCliente = ce.cliente_id
LEFT JOIN Emprestimo e ON c.idCliente = e.cliente_id
LEFT JOIN Livro l ON e.livro_id = l.idLivro
WHERE e.idEmprestimo IS NULL
GROUP BY c.idCliente, c.nome, l.titulo
ORDER BY c.nome ASC;

-- 3.3. Relatório de Indicadores e Agrupamento (INNER JOIN + GROUP BY + Agregações)
SELECT
    c.nome AS leitor,
    COUNT(e.idEmprestimo) AS total_emprestimos,
    SUM(e.multa_aplicada) AS total_multas,
    ROUND(AVG(e.multa_aplicada), 2) AS media_multa
FROM Emprestimo e
INNER JOIN Cliente c ON e.cliente_id = c.idCliente
INNER JOIN Livro l ON e.livro_id = l.idLivro
GROUP BY c.idCliente, c.nome
ORDER BY total_emprestimos DESC, total_multas DESC;