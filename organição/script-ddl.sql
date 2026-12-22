-- 1. O que é SQL?
-- R: Linguagem de consulta estruturada que permitir criar, gerenciar, atualizar e modificar
-- 
-- 2. O que é DDL?
-- R: Linguagem de definição de dados e contém comandos interador, por exemplo, CREATE, ALTER e DROP
--
-- 3. O que é
-- Removendo o banco de dados caso ele exista
DROP DATABASE IF EXISTS Biblioteca;

-- Criando o banco de dados

CREATE DATABASE Biblioteca;
USE Biblioteca;

-- Tabela de Clientes (Leitores)
CREATE TABLE Cliente (
    idCliente INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(125) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    matricula CHAR(14) NOT NULL UNIQUE,
    senha VARCHAR(125) NOT NULL
);

-- Tabela de Livros
CREATE TABLE Livro (
    idLivro INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    autor VARCHAR(150) NOT NULL,
    quantidade INT UNSIGNED NOT NULL DEFAULT 1
);

-- Tabela de Empréstimos
CREATE TABLE Emprestimo (
    idEmprestimo INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT UNSIGNED NOT NULL,
    livro_id INT UNSIGNED NOT NULL,
    data_emprestimo DATE NOT NULL,
    data_devolucao DATE NOT NULL,
    status ENUM('Ativo', 'Devolvido', 'Atrasado') NOT NULL DEFAULT 'Ativo',
    CONSTRAINT fk_emprestimo_cliente FOREIGN KEY (cliente_id) REFERENCES Cliente(idCliente),
    CONSTRAINT fk_emprestimo_livro FOREIGN KEY (livro_id) REFERENCES Livro(idLivro)
);

-- =======================================================================
-- ETAPA 1: EVOLUÇÃO DA ESTRUTURA DO BANCO
-- =======================================================================

-- Regra de Negócio 1 (Tabela Cliente):
-- A gestão precisa controlar se o leitor ainda está disposto a pegar livros emprestados
-- (bloqueio por pendências) sem precisar apagar seu cadastro histórico
ALTER TABLE Cliente
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE,
    MODIFY COLUMN nome VARCHAR(200) NOT NULL;

-- Regra de Negócio 2 (Tabela Emprestimo):
-- Conforme previsto no escopo da biblioteca, passou a ser necessário registrar
-- a penalidade financeira (multa) em caso de atraso e acompanhar se o usuário
-- concluiu ou desistiu da leitura da obra.
ALTER TABLE Emprestimo
    ADD COLUMN multa_aplicada DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (multa_aplicada >= 0),
    ADD COLUMN status_leitura ENUM('Em andamento', 'Concluido', 'Desistiu') NOT NULL DEFAULT 'Em andamento';