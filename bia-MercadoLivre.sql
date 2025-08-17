-- ========= CRIAÇÃO DAS TABELAS =========

-- Limpa as tabelas se elas já existirem, para permitir reexecutar o script
DROP TABLE IF EXISTS Favoritos, ItensCompra, Compras, Produtos, Enderecos, Clientes, Vendedores, Entregadores CASCADE;

-- Vendedores: Quem vende os produtos.
CREATE TABLE Vendedores (
    id SERIAL PRIMARY KEY,
    nome_loja VARCHAR(100) NOT NULL,
    cnpj VARCHAR(18) UNIQUE NOT NULL, -- Formato: XX.XXX.XXX/0001-XX
    email VARCHAR(100) UNIQUE NOT NULL,
    data_cadastro TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Clientes: Quem compra os produtos.
CREATE TABLE Clientes (
    id SERIAL PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL, -- Formato: XXX.XXX.XXX-XX
    email VARCHAR(100) UNIQUE NOT NULL,
    telefone VARCHAR(20),
    data_cadastro TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Entregadores: Responsáveis pela entrega das compras.
CREATE TABLE Entregadores (
    id SERIAL PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL,
    veiculo VARCHAR(50) -- Ex: Moto, Carro, Van
);

-- Endereços: Relacionado a um Cliente (1-N). Um cliente pode ter vários endereços.
CREATE TABLE Enderecos (
    id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL,
    cep VARCHAR(9) NOT NULL, -- Formato: XXXXX-XXX
    logradouro VARCHAR(200) NOT NULL,
    numero VARCHAR(20),
    complemento VARCHAR(100),
    cidade VARCHAR(100) NOT NULL,
    estado VARCHAR(2) NOT NULL, -- Sigla, ex: SP, RJ
    tipo VARCHAR(50) DEFAULT 'Residencial', -- Ex: Residencial, Comercial
    FOREIGN KEY (cliente_id) REFERENCES Clientes(id) ON DELETE CASCADE -- Se o cliente for deletado, seus endereços também são.
);

-- Produtos: O que é vendido. Relacionado a um Vendedor (1-N). Um vendedor pode ter vários produtos.
CREATE TABLE Produtos (
    id SERIAL PRIMARY KEY,
    vendedor_id INT NOT NULL,
    nome VARCHAR(200) NOT NULL,
    descricao TEXT,
    preco NUMERIC(10, 2) NOT NULL CHECK (preco > 0),
    estoque INT NOT NULL CHECK (estoque >= 0),
    categoria VARCHAR(100),
    data_adicionado TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (vendedor_id) REFERENCES Vendedores(id) ON DELETE CASCADE -- Se o vendedor sair, seus produtos são removidos.
);

-- Compras: Registra um pedido feito por um cliente.
CREATE TABLE Compras (
    id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL,
    endereco_entrega_id INT NOT NULL,
    entregador_id INT, -- Pode ser nulo inicialmente e atribuído depois
    data_compra TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    status_pedido VARCHAR(50) NOT NULL DEFAULT 'Processando', -- Ex: Processando, Enviado, Entregue
    valor_total NUMERIC(12, 2) NOT NULL,
    FOREIGN KEY (cliente_id) REFERENCES Clientes(id) ON DELETE RESTRICT, -- Não deixa deletar cliente se tiver compra
    FOREIGN KEY (endereco_entrega_id) REFERENCES Enderecos(id) ON DELETE RESTRICT,
    FOREIGN KEY (entregador_id) REFERENCES Entregadores(id) ON DELETE SET NULL -- Se o entregador for demitido, a compra não é cancelada.
);

-- ItensCompra: Tabela de junção para o relacionamento N-N entre Compras e Produtos.
CREATE TABLE ItensCompra (
    compra_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario NUMERIC(10, 2) NOT NULL, -- Preço no momento da compra
    PRIMARY KEY (compra_id, produto_id), -- Chave primária composta
    FOREIGN KEY (compra_id) REFERENCES Compras(id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES Produtos(id) ON DELETE RESTRICT -- Não deixa deletar o produto se ele estiver em uma compra.
);

-- Favoritos: Tabela de junção para o relacionamento N-N entre Clientes e Produtos.
CREATE TABLE Favoritos (
    cliente_id INT NOT NULL,
    produto_id INT NOT NULL,
    data_favoritado TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (cliente_id, produto_id), -- Chave primária composta
    FOREIGN KEY (cliente_id) REFERENCES Clientes(id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES Produtos(id) ON DELETE CASCADE
);


-- ========= INSERÇÃO DE VALORES (DADOS DE EXEMPLO) =========

-- Inserindo Vendedores
INSERT INTO Vendedores (nome_loja, cnpj, email) VALUES
('TecnoTudo', '11.222.333/0001-44', 'contato@tecnotudo.com'),
('Casa & Cia', '22.333.444/0001-55', 'vendas@casaecia.com.br');

-- Inserindo Clientes
INSERT INTO Clientes (nome_completo, cpf, email, telefone) VALUES
('João da Silva', '111.222.333-44', 'joao.silva@email.com', '(11) 98765-4321'),
('Maria Oliveira', '222.333.444-55', 'maria.o@email.com', '(21) 91234-5678');

-- Inserindo Entregadores
INSERT INTO Entregadores (nome_completo, cpf, veiculo) VALUES
('Carlos Souza', '333.444.555-66', 'Moto'),
('Ana Pereira', '444.555.666-77', 'Carro');

-- Inserindo Endereços para os Clientes
-- Endereços do João (ID 1)
INSERT INTO Enderecos (cliente_id, cep, logradouro, numero, cidade, estado) VALUES
(1, '01001-000', 'Praça da Sé', '100', 'São Paulo', 'SP'),
(1, '04538-132', 'Av. Brigadeiro Faria Lima', '1571', 'São Paulo', 'SP');
-- Endereço da Maria (ID 2)
INSERT INTO Enderecos (cliente_id, cep, logradouro, numero, cidade, estado) VALUES
(2, '20031-912', 'Av. Graça Aranha', '1', 'Rio de Janeiro', 'RJ');

-- Inserindo Produtos
INSERT INTO Produtos (vendedor_id, nome, descricao, preco, estoque, categoria) VALUES
(1, 'Smartphone Modelo X', 'Smartphone com 128GB de armazenamento e câmera de 48MP.', 1999.90, 50, 'Eletrônicos'),
(1, 'Notebook Gamer Pro', 'Notebook com placa de vídeo dedicada e 16GB RAM.', 5499.50, 20, 'Eletrônicos'),
(2, 'Kit de Panelas Antiaderente', 'Conjunto com 5 panelas de alta qualidade.', 299.00, 100, 'Casa e Cozinha'),
(2, 'Luminária de Mesa LED', 'Luminária flexível com controle de intensidade.', 89.90, 150, 'Decoração');

-- Inserindo uma Compra para o João
-- Primeiro, a compra geral. O valor total é a soma dos itens.
INSERT INTO Compras (cliente_id, endereco_entrega_id, entregador_id, status_pedido, valor_total) VALUES
(1, 1, 1, 'Enviado', 2089.80); -- Compra ID 1, João comprou um Smartphone e uma Luminária.

-- Agora, os itens dessa compra (ID 1)
INSERT INTO ItensCompra (compra_id, produto_id, quantidade, preco_unitario) VALUES
(1, 1, 1, 1999.90), -- 1 Smartphone
(1, 4, 1, 89.90);    -- 1 Luminária

-- Inserindo uma Compra para a Maria
INSERT INTO Compras (cliente_id, endereco_entrega_id, entregador_id, status_pedido, valor_total) VALUES
(2, 3, 2, 'Processando', 5499.50); -- Compra ID 2, Maria comprou um Notebook.

-- Itens da compra da Maria (ID 2)
INSERT INTO ItensCompra (compra_id, produto_id, quantidade, preco_unitario) VALUES
(2, 2, 1, 5499.50); -- 1 Notebook

-- Inserindo Favoritos
-- João (ID 1) favoritou o Notebook (ID 2)
INSERT INTO Favoritos (cliente_id, produto_id) VALUES (1, 2);
-- Maria (ID 2) favoritou o Kit de Panelas (ID 3) e o Smartphone (ID 1)
INSERT INTO Favoritos (cliente_id, produto_id) VALUES (2, 3);
INSERT INTO Favoritos (cliente_id, produto_id) VALUES (2, 1);