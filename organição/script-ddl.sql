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

-- =======================================================================
--O leitor só tem um matricula
--requição de livro
-- =======================================================================
DROP DATABASE IF EXISTS Biblioteca;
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


CREATE TABLE Livro (
    idPedido INT UNSIGNED NOT NULL,
    titulo VARCHAR(100) NOT NULL,
    autor VARCHAR(150) NOT NULL
    quantidade INT UNSIGNED NOT NULL,
);

CREATE TABLE emprestimos (
    Cliente_id INT NOT NULL,
    livro_id INT NOT NULL,
    data_emprestimo DATE NOT NULL,
    data_devolucao DATE NOT NULL,
    status ENUM('Ativo', 'Devolvido', 'Atrasado') DEFAULT 'Ativo',
    FOREIGN KEY (usuario_id) REFERENCES Cliente(id),
    FOREIGN KEY (livro_id) REFERENCES livros(id)
);
