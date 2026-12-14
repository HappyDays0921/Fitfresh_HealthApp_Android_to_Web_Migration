-- Fit-Fresh schema (MySQL 8)  ※ 다시 실행하면 기존 데이터가 모두 지워집니다 (개발용)
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS disease_food_;
DROP TABLE IF EXISTS food_link_;
DROP TABLE IF EXISTS food_item_;
DROP TABLE IF EXISTS diagnosis_score_;
DROP TABLE IF EXISTS diagnosis_result_;
DROP TABLE IF EXISTS survey_question_;
DROP TABLE IF EXISTS disease_;
DROP TABLE IF EXISTS age_group_average_;
DROP TABLE IF EXISTS meal_record_;
DROP TABLE IF EXISTS food_category_;
DROP TABLE IF EXISTS users_;
SET FOREIGN_KEY_CHECKS = 1;

-- 회원 ---------------------------------------------------------
CREATE TABLE users_ (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    login_id   VARCHAR(50)  NOT NULL,
    password   VARCHAR(100) NOT NULL COMMENT 'BCrypt 해시(60자)',
    name       VARCHAR(50)  NOT NULL,
    age        INT          NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_users_login_id (login_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 식습관 진단 ----------------------------------------------------
CREATE TABLE food_category_ (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    name       VARCHAR(50)  NOT NULL,
    example    VARCHAR(100) NULL,
    carbo      DECIMAL(6,2) NOT NULL,
    protein    DECIMAL(6,2) NOT NULL,
    fat        DECIMAL(6,2) NOT NULL,
    sort_order INT          NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE meal_record_ (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    user_id    BIGINT       NOT NULL,
    meal_type  VARCHAR(10)  NOT NULL COMMENT 'BREAKFAST / LUNCH / DINNER',
    eaten_date DATE         NOT NULL,
    carbo      DECIMAL(7,2) NOT NULL,
    protein    DECIMAL(7,2) NOT NULL,
    fat        DECIMAL(7,2) NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_meal_record_user_date (user_id, eaten_date),
    CONSTRAINT fk_meal_record_user FOREIGN KEY (user_id) REFERENCES users_ (id),
    CONSTRAINT ck_meal_record_type CHECK (meal_type IN ('BREAKFAST','LUNCH','DINNER'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE age_group_average_ (
    id      BIGINT       NOT NULL AUTO_INCREMENT,
    age_min INT          NOT NULL,
    age_max INT          NOT NULL,
    carbo   DECIMAL(7,2) NOT NULL,
    protein DECIMAL(7,2) NOT NULL,
    fat     DECIMAL(7,2) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 만성질환 진단 --------------------------------------------------
CREATE TABLE disease_ (
    id      BIGINT       NOT NULL AUTO_INCREMENT,
    code    VARCHAR(20)  NOT NULL,
    name    VARCHAR(50)  NOT NULL,
    cause_1 VARCHAR(255) NOT NULL,
    cause_2 VARCHAR(255) NOT NULL,
    cause_3 VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_disease_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE survey_question_ (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    disease_id BIGINT       NOT NULL,
    seq        INT          NOT NULL,
    content    VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_survey_question_seq (seq),
    CONSTRAINT fk_survey_question_disease FOREIGN KEY (disease_id) REFERENCES disease_ (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE diagnosis_result_ (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    user_id    BIGINT       NOT NULL,
    height     DECIMAL(5,1) NOT NULL COMMENT 'cm',
    weight     DECIMAL(5,1) NOT NULL COMMENT 'kg',
    bmi        DECIMAL(4,1) NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_diagnosis_result_user (user_id, created_at),
    CONSTRAINT fk_diagnosis_result_user FOREIGN KEY (user_id) REFERENCES users_ (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE diagnosis_score_ (
    id            BIGINT NOT NULL AUTO_INCREMENT,
    result_id     BIGINT NOT NULL,
    disease_id    BIGINT NOT NULL,
    checked_count INT    NOT NULL,
    total_count   INT    NOT NULL,
    percentage    INT    NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_diagnosis_score (result_id, disease_id),
    CONSTRAINT fk_diagnosis_score_result  FOREIGN KEY (result_id)  REFERENCES diagnosis_result_ (id),
    CONSTRAINT fk_diagnosis_score_disease FOREIGN KEY (disease_id) REFERENCES disease_ (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 음식 추천 ------------------------------------------------------
CREATE TABLE food_item_ (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    code       VARCHAR(30)  NOT NULL,
    name       VARCHAR(50)  NOT NULL,
    image_name VARCHAR(100) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_food_item_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE food_link_ (
    id           BIGINT        NOT NULL AUTO_INCREMENT,
    food_item_id BIGINT        NOT NULL,
    title        VARCHAR(300)  NOT NULL,
    url          VARCHAR(1000) NOT NULL,
    PRIMARY KEY (id),
    KEY idx_food_link_item (food_item_id),
    CONSTRAINT fk_food_link_item FOREIGN KEY (food_item_id) REFERENCES food_item_ (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE disease_food_ (
    id           BIGINT NOT NULL AUTO_INCREMENT,
    disease_id   BIGINT NOT NULL,
    food_item_id BIGINT NOT NULL,
    rank_no      INT    NOT NULL COMMENT '추천 순서 1~3',
    PRIMARY KEY (id),
    UNIQUE KEY uk_disease_food (disease_id, food_item_id),
    CONSTRAINT fk_disease_food_disease FOREIGN KEY (disease_id)   REFERENCES disease_ (id),
    CONSTRAINT fk_disease_food_item    FOREIGN KEY (food_item_id) REFERENCES food_item_ (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
