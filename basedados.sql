CREATE DATABASE IF NOT EXISTS db_ecofrota
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_0900_ai_ci;

use db_ecofrota;

create table marca(
    id TINYINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    nome_marca VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE modelo (
    id SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    id_marca TINYINT UNSIGNED NOT NULL,
    nome_modelo VARCHAR(50) NOT NULL,
    ano_lancamento YEAR NOT NULL,
    numero_lugares TINYINT UNSIGNED NOT NULL,
    numero_portas TINYINT UNSIGNED NOT NULL,
    autonomia SMALLINT UNSIGNED NOT NULL,
    potencia SMALLINT UNSIGNED NOT NULL,
    peso SMALLINT UNSIGNED NOT NULL,
    comprimento SMALLINT UNSIGNED NOT NULL,
    largura SMALLINT UNSIGNED NOT NULL,
    UNIQUE (nome_modelo, ano_lancamento),
    FOREIGN KEY (id_marca) REFERENCES marca(id) ON DELETE RESTRICT
);
    
CREATE TABLE veiculo (
    id SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    id_modelo SMALLINT UNSIGNED NOT NULL,
    cor ENUM('Branco', 'Preto', 'Cinzento', 'Vermelho', 'Azul', 'Verde', 'Turquesa') NOT NULL,
    disponibilidade ENUM('Disponível', 'Alugado', 'Manutenção', 'Em carregamento') DEFAULT 'Disponível' NOT NULL,
    bateria TINYINT UNSIGNED NOT NULL,
    bateria_saude TINYINT UNSIGNED,
    matricula CHAR(6) UNIQUE NOT NULL,
    imagem VARCHAR(30),
    FOREIGN KEY (id_modelo) REFERENCES modelo(id) ON DELETE RESTRICT,
    CHECK (bateria BETWEEN 0 AND 100),
    CHECK (bateria_saude BETWEEN 0 AND 100)
);
    
CREATE TABLE posto_carregamento (
    id TINYINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    ritmo_carregamento SMALLINT UNSIGNED NOT NULL,
    estado ENUM('Disponível', 'Ocupado', 'Manutenção') DEFAULT 'Disponível'
);
    
CREATE TABLE carregamento (
    id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    id_veiculo SMALLINT UNSIGNED,
    id_posto_carregamento TINYINT UNSIGNED,
    data_inicio DATETIME NOT NULL,
    data_fim DATETIME,
    bateria_inicial TINYINT UNSIGNED NOT NULL,
    bateria_final TINYINT UNSIGNED,
    energia_carregada SMALLINT UNSIGNED,
    FOREIGN KEY (id_veiculo) REFERENCES veiculo(id) ON DELETE SET NULL,
	FOREIGN KEY (id_posto_carregamento) REFERENCES posto_carregamento(id) ON DELETE SET NULL,
	CHECK (bateria_inicial BETWEEN 0 AND 100),
	CHECK (bateria_final BETWEEN 0 AND 100),
	CHECK (data_fim > data_inicio)
);
    
INSERT INTO marca (nome_marca) VALUES
    ('Tesla'),
    ('Nissan'),
    ('Renault'),
    ('Volkswagen'),
    ('Hyundai'),
    ('Kia'),
    ('Peugeot'),
    ('BMW'),
    ('Polestar'),
    ('Audi')
;

INSERT INTO modelo (
    id_marca,
    nome_modelo,
    ano_lancamento,
    numero_lugares,
    numero_portas,
    autonomia,
    potencia,
    peso,
    comprimento,
    largura
) VALUES
    (1, 'Model 3', 2017, 5, 4, 490, 208, 1765, 469, 185),
    (2, 'Leaf', 2018, 5, 5, 270, 110, 1580, 449, 179),
    (3, 'Zoe', 2019, 5, 5, 390, 100, 1502, 409, 179),
    (4, 'ID.4', 2021, 5, 5, 520, 150, 2124, 458, 185),
    (5, 'KAUAI EV', 2018, 5, 5, 484, 150, 1685, 418, 180),
    (6, 'EV6', 2021, 5, 5, 528, 168, 1985, 468, 188),
    (7, 'e-208', 2019, 5, 5, 340, 100, 1455, 405, 174),
    (8, 'i4', 2021, 5, 5, 590, 250, 2050, 478, 185),
    (9, '2', 2020, 5, 5, 470, 170, 1990, 460, 186),
    (10, 'Q4 e-tron', 2021, 5, 5, 510, 150, 2125, 459, 186)
;
    
INSERT INTO veiculo (
    id_modelo,
    cor,
    disponibilidade,
    bateria,
    bateria_saude,
    matricula,
    imagem
) VALUES
    (1, 'Branco', 'Disponível', 100, 99, 'AA01EC', 'tesla-model3-branco.png'),
    (2, 'Turquesa', 'Alugado', 80, 94, 'AB02EC', 'nissan-leaf-turquesa.png'),
    (3, 'Azul', 'Disponível', 45, 96, 'AC03EC', 'renault-zoe-azul.png'),
    (4, 'Azul', 'Em carregamento', 15, 98, 'AD04EC', 'volkswagem-id.4-azul.png'),
    (5, 'Cinzento', 'Disponível', 90, 97, 'AE05EC', 'hyundai-kauai_ev-cinza.png'),
    (6, 'Cinzento', 'Alugado', 60, 99, 'AF06EC', 'kia_ev6-cinza.png'),
    (7, 'Cinzento', 'Disponível', 100, 97, 'AG07EC', 'peugeot-e_208-cinza.png'),
    (8, 'Preto', 'Manutenção', 30, 95, 'AH08EC', 'bmw-i4-preto.png'),
    (9, 'Branco', 'Em carregamento', 5, 98, 'AI09EC', 'polestar-2-branco.png'),
    (10, 'Verde', 'Disponível', 75, 100, 'AJ10EC', 'audi-q4_e_tron-verde.png')
;

INSERT INTO posto_carregamento (
    ritmo_carregamento,
    estado
) VALUES
    (100, 'Ocupado'),
    (100, 'Ocupado'),
    (100, 'Disponível'),
    (100, 'Disponível'),
    (100, 'Disponível'),
    (100, 'Manutenção'), 
    (100, 'Manutenção'), 
	(100, 'Disponível'),
    (100, 'Disponível'),
    (100, 'Disponível');
    
INSERT INTO carregamento (
    id_veiculo,
    id_posto_carregamento,
    data_inicio,
    data_fim,
    bateria_inicial,
    bateria_final,
    energia_carregada
) VALUES
    (8, 6, '2026-12-02 10:00:00', '2026-12-02 10:39:00', 15, 96, 65),
    (2, 7, '2026-12-03 11:20:00', '2026-12-03 11:35:00', 18, 80, 25),
    (3, 9, '2026-12-04 11:00:00', '2026-12-04 11:21:00', 18, 85, 35),
    (1, 3, '2026-12-05 09:15:00', '2026-12-05 09:45:00', 17, 100, 50),
    (7, 4, '2026-12-05 14:00:00', '2026-12-05 14:24:00', 20, 100, 40),
    (6, 10, '2026-12-06 08:30:00', '2026-12-06 09:03:00', 9, 80, 55),
    (5, 5, '2026-12-06 10:10:00', '2026-12-06 10:34:00', 28, 90, 40),
    (10, 8, '2026-12-06 16:20:00', '2026-12-06 16:47:00', 17, 75, 45),
    (4, 1, '2026-12-07 15:27:00', NULL, 10, NULL, NULL),
    (9, 2, '2026-12-07 15:28:00', NULL, 2, NULL, NULL)
;