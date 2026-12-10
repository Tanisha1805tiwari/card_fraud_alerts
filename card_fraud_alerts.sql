CREATE DATABASE CardFraudDB;

USE CardFraudDB;
CREATE TABLE Card (
    card_id INT PRIMARY KEY,
    card_holder VARCHAR(100),
    card_number VARCHAR(20),
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE Merchant (
    merchant_id INT PRIMARY KEY,
    merchant_name VARCHAR(100),
    city VARCHAR(50),
    category VARCHAR(50)
);

CREATE TABLE CardTxn (
    txn_id INT PRIMARY KEY AUTO_INCREMENT,
    card_id INT,
    merchant_id INT,
    amount DECIMAL(10,2),
    txn_time DATETIME,

    FOREIGN KEY (card_id) REFERENCES Card(card_id),
    FOREIGN KEY (merchant_id) REFERENCES Merchant(merchant_id)
);

CREATE TABLE Alert (
    alert_id INT PRIMARY KEY AUTO_INCREMENT,
    card_id INT,
    txn1_id INT,
    txn2_id INT,
    alert_message VARCHAR(255),
    alert_time DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (card_id) REFERENCES Card(card_id),
    FOREIGN KEY (txn1_id) REFERENCES CardTxn(txn_id),
    FOREIGN KEY (txn2_id) REFERENCES CardTxn(txn_id)
);

INSERT INTO Card VALUES
(101, 'Rahul', '123456789012', 'ACTIVE'),
(102, 'Priya', '987654321098', 'ACTIVE');

INSERT INTO Merchant VALUES
(1, 'ABC Store', 'Bangalore', 'Shopping'),
(2, 'XYZ Mall', 'Mumbai', 'Shopping'),
(3, 'Fresh Mart', 'Bangalore', 'Grocery'),
(4, 'City Cafe', 'Chennai', 'Food');

INSERT INTO CardTxn
(card_id, merchant_id, amount, txn_time)
VALUES
(101, 1, 2000, '2026-12-10 10:00:00'),
(102, 3, 500, '2026-12-10 10:02:00');

INSERT INTO CardTxn
(card_id, merchant_id, amount, txn_time)
VALUES
(101, 2, 5000, '2026-12-10 10:07:00');

SELECT
    t1.card_id,
    t1.txn_id AS Transaction1,
    t2.txn_id AS Transaction2,
    m1.city AS City1,
    m2.city AS City2,
    t1.txn_time AS Time1,
    t2.txn_time AS Time2
FROM CardTxn t1

JOIN CardTxn t2
    ON t1.card_id = t2.card_id
    AND t1.txn_id < t2.txn_id

JOIN Merchant m1
    ON t1.merchant_id = m1.merchant_id

JOIN Merchant m2
    ON t2.merchant_id = m2.merchant_id

WHERE m1.city <> m2.city
AND ABS(TIMESTAMPDIFF(SECOND,
    t1.txn_time, t2.txn_time)) <= 600;

DELIMITER //

CREATE PROCEDURE ProcessTransaction(
    IN p_card_id INT,
    IN p_merchant_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_txn_time DATETIME
)

BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_txn_id INT;
    DECLARE v_alert_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status INTO v_status
    FROM Card
    WHERE card_id = p_card_id
    FOR UPDATE;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Card is blocked or inactive';
    END IF;

    INSERT INTO CardTxn
    (card_id, merchant_id, amount, txn_time)
    VALUES
    (p_card_id, p_merchant_id, p_amount, p_txn_time);

    SET v_txn_id = LAST_INSERT_ID();

    INSERT INTO Alert
    (card_id, txn1_id, txn2_id, alert_message)

    SELECT
        p_card_id,
        t.txn_id,
        v_txn_id,
        'Fraud detected: Card used in two cities within 10 minutes'

    FROM CardTxn t

    JOIN Merchant m1
        ON t.merchant_id = m1.merchant_id

    JOIN Merchant m2
        ON m2.merchant_id = p_merchant_id

    WHERE t.card_id = p_card_id
    AND t.txn_id <> v_txn_id
    AND m1.city <> m2.city
    AND ABS(TIMESTAMPDIFF(
        SECOND, t.txn_time, p_txn_time
    )) <= 600;

    SET v_alert_count = ROW_COUNT();

    IF v_alert_count > 0 THEN

        UPDATE Card
        SET status = 'BLOCKED'
        WHERE card_id = p_card_id;

    END IF;

    COMMIT;

END //

DELIMITER ;

CALL ProcessTransaction(
    101,
    2,
    5000,
    '2026-12-10 10:07:00'
);

SELECT * FROM Card;
SELECT * FROM Alert;
SELECT * FROM CardTxn;
