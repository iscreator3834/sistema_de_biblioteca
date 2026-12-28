-- 1. O que é SQL?
-- R: Linguagem de consulta estruturada que permite criar, gerenciar, atualizar e modificar
--
-- 2. O que é DDL?
-- R: Linguagem de definição de dados e contém comandos estruturais, por exemplo, CREATE, ALTER e DROP

-- Removendo o banco de dados caso ele exista
DROP DATABASE IF EXISTS Biblioteca;

-- Criando o banco de dados
CREATE DATABASE Biblioteca;
USE Biblioteca;

-- Tabela de Clientes (Leitores)
CREATE TABLE Cliente (
    idCliente INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(125) NOT NULL,
    matricula CHAR(14) NOT NULL UNIQUE,
    senha VARCHAR(125) NOT NULL
);

-- Tabela de E-mails dos Clientes (Atributo Multivalorado - 1FN)
CREATE TABLE Cliente_Email (
    idEmail INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT UNSIGNED NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    principal BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_cliente_email_cliente FOREIGN KEY (cliente_id)
        REFERENCES Cliente(idCliente)
        ON DELETE CASCADE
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
ALTER TABLE Cliente
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE,
    MODIFY COLUMN nome VARCHAR(200) NOT NULL;

-- Regra de Negócio 2 (Tabela Emprestimo):
ALTER TABLE Emprestimo
    ADD COLUMN multa_aplicada DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (multa_aplicada >= 0),
    ADD COLUMN status_leitura ENUM('Em andamento', 'Concluido', 'Desistiu') NOT NULL DEFAULT 'Em andamento';