SET NAMES utf8mb4;
DROP DATABASE IF EXISTS ch17;
CREATE DATABASE ch17 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE ch17;

CREATE TABLE ausertable (
    id int NOT NULL AUTO_INCREMENT,
    aname varchar(50) NOT NULL,
    apwd varchar(50) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE busertable (
    id int NOT NULL AUTO_INCREMENT,
    bemail varchar(50) NOT NULL,
    bpwd varchar(32) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_bemail (bemail)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE goodstype (
    id int NOT NULL AUTO_INCREMENT,
    typename varchar(50) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE goodstable (
    id int NOT NULL AUTO_INCREMENT,
    gname varchar(50) NOT NULL,
    goprice double NOT NULL,
    grprice double NOT NULL,
    gstore int NOT NULL,
    gpicture varchar(100) NOT NULL,
    isshow tinyint NOT NULL,
    goodstype_id int NOT NULL,
    PRIMARY KEY (id),
    KEY idx_goodstype (goodstype_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE carttable (
    id int NOT NULL AUTO_INCREMENT,
    busertable_id int NOT NULL,
    goodstable_id int NOT NULL,
    shoppingnum int NOT NULL,
    PRIMARY KEY (id),
    KEY idx_cart_user (busertable_id),
    KEY idx_cart_goods (goodstable_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE focustable (
    id int NOT NULL AUTO_INCREMENT,
    goodstable_id int NOT NULL,
    busertable_id int NOT NULL,
    focustime datetime NOT NULL,
    PRIMARY KEY (id),
    KEY idx_focus_user (busertable_id),
    KEY idx_focus_goods (goodstable_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orderbasetable (
    id int NOT NULL AUTO_INCREMENT,
    busertable_id int NOT NULL,
    amount double NOT NULL,
    status tinyint NOT NULL,
    orderdate datetime NOT NULL,
    PRIMARY KEY (id),
    KEY idx_order_user (busertable_id),
    KEY idx_order_date (orderdate)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orderdetail (
    id int NOT NULL AUTO_INCREMENT,
    orderbasetable_id int NOT NULL,
    goodstable_id int NOT NULL,
    shoppingnum int NOT NULL,
    PRIMARY KEY (id),
    KEY idx_detail_order (orderbasetable_id),
    KEY idx_detail_goods (goodstable_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO ausertable (id, aname, apwd) VALUES (1, 'admin', '123456');

INSERT INTO busertable (id, bemail, bpwd) VALUES
(1, 'chenheng@126.com', 'e10adc3949ba59abbe56e057f20f883e'),
(2, 'lisi@126.com', 'e10adc3949ba59abbe56e057f20f883e');

INSERT INTO goodstype (id, typename) VALUES
(1, '服装'),
(2, '家电'),
(3, '水果'),
(4, '鲜花'),
(5, '化妆品'),
(6, '孕婴');

INSERT INTO goodstable (id, gname, goprice, grprice, gstore, gpicture, isshow, goodstype_id) VALUES
(1, '服装88', 800, 700, 40000, 'g1.svg', 1, 1),
(2, '微波炉98', 400, 300, 100, 'g2.svg', 0, 2),
(3, '鲜花99', 70, 60, 200, 'g3.svg', 0, 4),
(4, '化妆品66', 600, 500, 50, 'g4.svg', 0, 5),
(5, '冰激凌88', 90, 80, 300, 'g5.svg', 0, 3),
(6, '化妆品1', 80, 50, 100, 'g6.svg', 0, 5),
(7, '苹果1', 10, 8, 500, 'g7.svg', 1, 3),
(8, '孕婴装', 120, 100, 60, 'g8.svg', 0, 6);

INSERT INTO carttable (id, busertable_id, goodstable_id, shoppingnum) VALUES
(1, 1, 1, 2),
(2, 1, 7, 3);

INSERT INTO focustable (id, goodstable_id, busertable_id, focustime) VALUES
(1, 3, 1, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(2, 4, 2, DATE_SUB(NOW(), INTERVAL 3 DAY));

INSERT INTO orderbasetable (id, busertable_id, amount, status, orderdate) VALUES
(1, 1, 2740, 1, DATE_SUB(NOW(), INTERVAL 40 DAY)),
(2, 1, 3100, 0, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(3, 2, 660, 1, DATE_SUB(NOW(), INTERVAL 90 DAY)),
(4, 1, 500, 1, DATE_SUB(NOW(), INTERVAL 100 DAY)),
(5, 2, 800, 1, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(6, 1, 300, 1, DATE_SUB(NOW(), INTERVAL 70 DAY)),
(7, 2, 100, 1, DATE_SUB(NOW(), INTERVAL 5 DAY));

INSERT INTO orderdetail (orderbasetable_id, goodstable_id, shoppingnum) VALUES
(1, 1, 1),
(1, 4, 4),
(1, 7, 5),
(2, 1, 4),
(2, 2, 1),
(3, 2, 2),
(3, 3, 1),
(4, 4, 1),
(5, 5, 10),
(6, 8, 3),
(7, 6, 2);
