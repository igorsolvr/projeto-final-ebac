USE projeto;

-- RECRIACAO E CARGA DA TABELA DE AVALIACOES

DROP TABLE IF EXISTS avaliacoes;

CREATE TABLE avaliacoes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    review_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    review_score TINYINT UNSIGNED,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,

    INDEX idx_avaliacoes_review_id (review_id),
    INDEX idx_avaliacoes_order_id (order_id)
);

SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = ON;

LOAD DATA LOCAL INFILE
'C:/Users/Igor/Desktop/Nova pasta (2)/olist_order_reviews_limpo.csv'
INTO TABLE avaliacoes
CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY ''

LINES TERMINATED BY 0x0A
IGNORE 1 LINES

(
    review_id,
    order_id,
    @review_score,
    @review_comment_title,
    @review_comment_message,
    @review_creation_date,
    @review_answer_timestamp
)

SET
    review_score =
        NULLIF(TRIM(@review_score), ''),

    review_comment_title =
        NULLIF(TRIM(@review_comment_title), ''),

    review_comment_message =
        NULLIF(TRIM(@review_comment_message), ''),

    review_creation_date =
        STR_TO_DATE(
            NULLIF(TRIM(@review_creation_date), ''),
            '%Y-%m-%d %H:%i:%s'
        ),

    review_answer_timestamp =
        STR_TO_DATE(
            NULLIF(TRIM(@review_answer_timestamp), ''),
            '%Y-%m-%d %H:%i:%s'
        );

-- Validacao dos dados

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT review_id) AS reviews_distintos,
    COUNT(DISTINCT order_id) AS pedidos_avaliados,
    MIN(review_score) AS menor_nota,
    MAX(review_score) AS maior_nota,
    SUM(review_score IS NULL) AS notas_nulas,
    SUM(review_creation_date IS NULL) AS datas_criacao_nulas,
    SUM(review_answer_timestamp IS NULL) AS datas_resposta_nulas
FROM avaliacoes;
	