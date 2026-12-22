USE Biblioteca;

-- =======================================================================
-- ETAPA 2 PARTE A: INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- =======================================================================

-- Investigação 1: Localizar clientes para atualização cadastral/status (Ana, Bruno e Carla)
SELECT idCliente, nome, email, ativo
FROM Cliente
WHERE idCliente IN (1, 2, 3);
-- Resultado encontrado:
-- | idCliente | nome         | email                  | ativo |
-- | 1         | Ana Silva    | ana.silva@email.com    | 1     |
-- | 2         | Bruno Costa  | bruno.costa@email.com  | 1     |
-- | 3         | Carla Mendes | carla.antigo@email.com | 1     |

-- Investigação 2: Localizar livros com erro de grafia no autor ou estoque baixo
SELECT idLivro, titulo, autor, quantidade
FROM Livro
WHERE autor LIKE '%Orwel%' OR quantidade <= 2;
-- Resultado encontrado:
-- | idLivro | titulo              | autor            | quantidade |
-- | 3       | Clean Code          | Robert C. Martin | 2          |
-- | 4       | 1984                | George Orwel     | 4          |
-- | 6       | Livro Teste Deletar | Autor Teste      | 1          |

-- Investigação 3: Localizar empréstimos afetados por feriado (26/09), atrasados ou sem status_leitura atualizado
SELECT idEmprestimo, cliente_id, livro_id, data_devolucao, status, multa_aplicada, status_leitura
FROM Emprestimo
WHERE data_devolucao = '2026-09-26'
   OR (status = 'Ativo' AND data_devolucao < '2026-09-20')
   OR (status = 'Devolvido' AND status_leitura = 'Em andamento');
-- Resultado encontrado:
-- | idEmprestimo | cliente_id | livro_id | data_devolucao | status    | multa_aplicada | status_leitura |
-- | 1            | 1          | 1        | 2026-09-20     | Devolvido | 0.00           | Em andamento   |
-- | 2            | 1          | 3        | 2026-09-26     | Ativo     | 0.00           | Em andamento   |
-- | 3            | 2          | 2        | 2026-09-10     | Ativo     | 0.00           | Em andamento   |
-- | 4            | 3          | 4        | 2026-09-15     | Devolvido | 0.00           | Em andamento   |

-- =======================================================================
-- ETAPA 2 - PARTE B: INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- =======================================================================

-- Investigação de registros de teste em Cliente e Livro
SELECT idCliente, nome, email FROM Cliente WHERE nome LIKE '%Teste%';
-- Resultado encontrado:
-- | idCliente | nome             | email        |
-- | 6         | Usuario Teste QA | teste@qa.com |

SELECT idLivro, titulo FROM Livro WHERE titulo LIKE '%Teste%';
-- Resultado encontrado:
-- | idLivro | titulo              |
-- | 6       | Livro Teste Deletar |

-- Verificação de dependências (Chaves Estrangeiras) na tabela filha Emprestimo
-- Regra de Integridade: Como o Cliente 6 e o Livro 6 possuem vínculo no Emprestimo 5,
-- a ordem obrigatória de exclusão é: 1º Emprestimo (id 5), 2º Cliente (id 6) e 3º Livro (id 6).
SELECT idEmprestimo, cliente_id, livro_id, status
FROM Emprestimo
WHERE cliente_id = 6 OR livro_id = 6;
-- Resultado encontrado:
-- | idEmprestimo | cliente_id | livro_id | status |
-- | 5            | 6          | 6        | Ativo  |

-- =======================================================================
-- ETAPA 3: RELATÓRIOS GERENCIAIS E ANÁLISES CRUZADAS
-- =======================================================================

-- 3.1. Relatório de Cruzamento Completo (INNER JOIN + ORDER BY)
-- Pergunta de negócio: Quais são os detalhes completos de todos os empréstimos ativos ou
-- concluídos (leitor, obra, datas, status e multa), priorizando os mais recentes e de maior multa?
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
-- Resultado encontrado:
-- | leitor            | livro        | data_emprestimo | data_devolucao | status    | multa_aplicada |
-- | Ana Beatriz Silva | Clean Code   | 2026-09-15      | 2026-09-27     | Ativo     | 0.00           |
-- | Ana Beatriz Silva | Dom Casmurro | 2026-09-10      | 2026-09-20     | Devolvido | 0.00           |
-- | Carla Mendes      | 1984         | 2026-09-05      | 2026-09-15     | Devolvido | 0.00           |
-- | Bruno Costa       | O Hobbit     | 2026-09-01      | 2026-09-10     | Atrasado  | 15.50          |

-- 3.2. Relatório de Ociosidade ou Pendências (LEFT JOIN + WHERE ... IS NULL)
-- Pergunta de negócio: Quais clientes cadastrados nunca realizaram nenhum empréstimo
-- na biblioteca, listados em ordem alfabética para campanhas de engajamento?
SELECT
    c.idCliente,
    c.nome AS leitor_inativo,
    c.email,
    l.titulo AS ultimo_livro
FROM Cliente c
LEFT JOIN Emprestimo e ON c.idCliente = e.cliente_id
LEFT JOIN Livro l ON e.livro_id = l.idLivro
WHERE e.idEmprestimo IS NULL
ORDER BY c.nome ASC;
-- Resultado encontrado:
-- | idCliente | leitor_inativo | email                 | ultimo_livro |
-- | 4         | Diego Souza    | diego.souza@email.com | NULL         |
-- | 5         | Elena Rocha    | elena.rocha@email.com | NULL         |

-- 3.3. Relatório de Indicadores e Agrupamento (INNER JOIN + GROUP BY + Agregações)
-- Pergunta de negócio: Qual o volume total de empréstimos, o total de multas acumuladas
-- e a média de multa por cliente, ordenados do cliente com mais empréstimos para o menor?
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
-- Resultado encontrado:
-- | leitor            | total_emprestimos | total_multas | media_multa |
-- | Ana Beatriz Silva | 2                 | 0.00         | 0.00        |
-- | Bruno Costa       | 1                 | 15.50        | 15.50       |
-- | Carla Mendes      | 1                 | 0.00         | 0.00        |