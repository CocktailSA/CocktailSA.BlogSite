SET NAMES utf8mb4;
DROP DATABASE IF EXISTS blog;
CREATE DATABASE blog DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE blog;

CREATE TABLE blog_admin (
    id int NOT NULL AUTO_INCREMENT,
    username varchar(50) NOT NULL,
    password varchar(32) NOT NULL,
    nickname varchar(50) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_admin_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE blog_category (
    id int NOT NULL AUTO_INCREMENT,
    name varchar(50) NOT NULL,
    slug varchar(50) NOT NULL,
    description varchar(200) DEFAULT NULL,
    sort_order int NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_category_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE blog_post (
    id int NOT NULL AUTO_INCREMENT,
    title varchar(150) NOT NULL,
    summary varchar(300) DEFAULT NULL,
    content mediumtext NOT NULL,
    category_id int NOT NULL,
    tags varchar(120) DEFAULT NULL,
    featured tinyint NOT NULL DEFAULT 0,
    status tinyint NOT NULL DEFAULT 1,
    views int NOT NULL DEFAULT 0,
    create_time datetime NOT NULL,
    update_time datetime NOT NULL,
    PRIMARY KEY (id),
    KEY idx_post_category (category_id),
    KEY idx_post_status (status),
    KEY idx_post_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE blog_message (
    id int NOT NULL AUTO_INCREMENT,
    nickname varchar(50) NOT NULL,
    email varchar(80) DEFAULT NULL,
    website varchar(120) DEFAULT NULL,
    content varchar(1000) NOT NULL,
    reply varchar(1000) DEFAULT NULL,
    status tinyint NOT NULL DEFAULT 1,
    create_time datetime NOT NULL,
    reply_time datetime DEFAULT NULL,
    PRIMARY KEY (id),
    KEY idx_message_status (status),
    KEY idx_message_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE blog_profile (
    id int NOT NULL,
    site_name varchar(50) NOT NULL,
    owner_name varchar(50) NOT NULL,
    tagline varchar(150) NOT NULL,
    bio varchar(500) NOT NULL,
    email varchar(100) DEFAULT NULL,
    github varchar(150) DEFAULT NULL,
    location varchar(100) DEFAULT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE blog_mood (
    id int NOT NULL,
    mood varchar(20) NOT NULL DEFAULT 'calm',
    label varchar(20) NOT NULL DEFAULT '平静',
    intensity decimal(4,2) NOT NULL DEFAULT 0.35,
    shape varchar(20) NOT NULL DEFAULT 'cube',
    speed int NOT NULL DEFAULT 24,
    line_weight decimal(4,2) NOT NULL DEFAULT 1.80,
    fill_mode varchar(20) NOT NULL DEFAULT 'plain',
    aux varchar(120) NOT NULL DEFAULT 'ring',
    accent_count int NOT NULL DEFAULT 1,
    source_count int NOT NULL DEFAULT 0,
    engine varchar(20) NOT NULL DEFAULT 'default',
    update_time datetime NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO blog_admin (id, username, password, nickname) VALUES
(1, 'admin', 'e10adc3949ba59abbe56e057f20f883e', 'CocktailSA.');

INSERT INTO blog_category (id, name, slug, description, sort_order) VALUES
(1, '设计', 'design', '关于极简、几何与秩序', 1),
(2, '技术', 'tech', 'Web 开发与工程实践', 2),
(3, '随笔', 'notes', '写作、思考与日常', 3),
(4, '生活', 'life', '阅读、观察与记录', 4);

INSERT INTO blog_profile (id, site_name, owner_name, tagline, bio, email, github, location) VALUES
(1, 'CocktailSA.', 'CocktailSA.', '记录与思考', 'CocktailSA. 的个人博客。', NULL, NULL, NULL);

INSERT INTO blog_mood (id, mood, label, intensity, shape, speed, line_weight, fill_mode, aux, accent_count, source_count, engine, update_time) VALUES
(1, 'calm', '平静', 0.35, 'cube', 24, 1.80, 'plain', 'ring', 1, 0, 'default', NOW());
