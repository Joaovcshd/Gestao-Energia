#CREATE DATABASE gestao_inteligente_energia;

#USE gestao_inteligente_energia;

#CREATE TABLE usuario (
#   id_usuario INT AUTO_INCREMENT PRIMARY KEY,
#    nome VARCHAR(100) NOT NULL,
#    email VARCHAR(100) NOT NULL UNIQUE,
#    senha_hash VARCHAR(255) NOT NULL,
#    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP);

#REATE TABLE residencia (
#    id_residencia INT AUTO_INCREMENT PRIMARY KEY,
#    id_usuario INT NOT NULL,
#    nome_residencia VARCHAR(60) NOT NULL,
#    endereco VARCHAR(150) NOT NULL,
#    CONSTRAINT fk_residencia_usuario
#        FOREIGN KEY (id_usuario)
#        REFERENCES usuario(id_usuario)
#        ON DELETE CASCADE
#        ON UPDATE CASCADE);

#CREATE TABLE equipamento (
#   id_equipamento INT AUTO_INCREMENT PRIMARY KEY,
#    id_residencia INT NOT NULL,
#    nome VARCHAR(80) NOT NULL,
#	categoria VARCHAR(50) NOT NULL,
#    potencia_watts DECIMAL(8,2) NOT NULL,
#    ativo BOOLEAN DEFAULT TRUE,
#    CONSTRAINT fk_equipamento_residencia
#        FOREIGN KEY (id_residencia)
#        REFERENCES residencia(id_residencia)
#        ON DELETE CASCADE
#        ON UPDATE CASCADE,
#    CONSTRAINT chk_potencia
#        CHECK (potencia_watts > 0));

#CREATE TABLE medicao (
#    id_medicao INT AUTO_INCREMENT PRIMARY KEY,
#    id_equipamento INT NOT NULL,
#    consumo_kwh DECIMAL(10,3) NOT NULL,
#   data_medicao DATETIME DEFAULT CURRENT_TIMESTAMP,
#    CONSTRAINT fk_medicao_equipamento
#        FOREIGN KEY (id_equipamento)
#        REFERENCES equipamento(id_equipamento)
#        ON DELETE CASCADE
#        ON UPDATE CASCADE,
#    CONSTRAINT chk_consumo
#        CHECK (consumo_kwh > 0));

#CREATE TABLE alerta (
#    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
#    id_medicao INT NOT NULL,
#    mensagem VARCHAR(255) NOT NULL,
#    data_alerta DATETIME DEFAULT CURRENT_TIMESTAMP,
#    status ENUM('PENDENTE', 'VISUALIZADO')
#        DEFAULT 'PENDENTE',
#    CONSTRAINT fk_alerta_medicao
#        FOREIGN KEY (id_medicao)
#        REFERENCES medicao(id_medicao)
#        ON DELETE CASCADE
#       ON UPDATE CASCADE);

#Consulta consumo e médias
CREATE VIEW vw_consumo_por_equipamento AS

SELECT
    e.id_equipamento,
    e.nome AS equipamento,
    e.categoria,
    r.nome_residencia,

    COUNT(m.id_medicao) AS quantidade_medicoes,

    COALESCE(SUM(m.consumo_kwh), 0) AS consumo_total,

    ROUND(AVG(m.consumo_kwh), 3) AS media_consumo,

    COALESCE(MAX(m.consumo_kwh), 0) AS maior_consumo

FROM equipamento e

INNER JOIN residencia r
    ON e.id_residencia = r.id_residencia

LEFT JOIN medicao m
    ON e.id_equipamento = m.id_equipamento

GROUP BY
    e.id_equipamento,
    e.nome,
    e.categoria,
    r.nome_residencia;

#Relaciona alertas às demais tabelas
CREATE VIEW vw_alertas_detalhados AS

SELECT
    a.id_alerta,
    u.nome AS usuario,
    r.nome_residencia,
    e.nome AS equipamento,
    m.consumo_kwh,
    a.mensagem,
    a.data_alerta,
    a.status

FROM alerta a

INNER JOIN medicao m
    ON a.id_medicao = m.id_medicao

INNER JOIN equipamento e
    ON m.id_equipamento = e.id_equipamento

INNER JOIN residencia r
    ON e.id_residencia = r.id_residencia

INNER JOIN usuario u
    ON r.id_usuario = u.id_usuario;
   
#responsável pela geração automática dos alertas
DELIMITER $$

CREATE TRIGGER trg_verificar_consumo
AFTER INSERT ON medicao

FOR EACH ROW

BEGIN

    DECLARE v_media DECIMAL(10,3);

    SELECT AVG(consumo_kwh)
    INTO v_media

    FROM medicao

    WHERE id_equipamento = NEW.id_equipamento
      AND id_medicao <> NEW.id_medicao;

    IF v_media IS NOT NULL
       AND NEW.consumo_kwh > v_media THEN

        INSERT INTO alerta (
            id_medicao,
            mensagem,
            data_alerta,
            status
        )

        VALUES (
            NEW.id_medicao,

            CONCAT(
                'Consumo de ',
                NEW.consumo_kwh,
                ' kWh acima da media historica de ',
                ROUND(v_media, 3),
                ' kWh.'
            ),

            NOW(),
            'PENDENTE'
        );

    END IF;

END$$

DELIMITER ;

#vai ser responsavel por registrar consumo
DELIMITER $$

CREATE PROCEDURE sp_registrar_medicao(

    IN p_id_equipamento INT,
    IN p_consumo_kwh DECIMAL(10,3),
    IN p_data_medicao DATETIME

)

BEGIN

    DECLARE v_existe INT DEFAULT 0;

    -- Verificar se o consumo é válido

    IF p_consumo_kwh IS NULL OR p_consumo_kwh <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'O consumo deve ser maior que zero';

    END IF;

    -- Verificar se o equipamento existe e está ativo

    SELECT COUNT(*)
    INTO v_existe

    FROM equipamento

    WHERE id_equipamento = p_id_equipamento
      AND ativo = TRUE;

    IF v_existe = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Equipamento inexistente ou inativo';

    END IF;

    -- Registrar a medição

    INSERT INTO medicao (
        id_equipamento,
        consumo_kwh,
        data_medicao
    )

    VALUES (
        p_id_equipamento,
        p_consumo_kwh,
        p_data_medicao
    );

    SELECT LAST_INSERT_ID() AS id_medicao_criada;

END$$

DELIMITER ;

