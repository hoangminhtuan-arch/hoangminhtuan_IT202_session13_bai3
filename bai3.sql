create database bai3_ss13;
use bai3_ss13;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT DEFAULT 0
);

CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(10,2) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO Medicines (medicine_name, price, stock_quantity)
VALUES
('Glycopeptide', 20000, 110),
('Amoxicillin', 36000, 40),
('Macrolid', 15000, 250);

DELIMITER //
CREATE TRIGGER trg_MedicinePriceAudit
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
        
    END IF;
    IF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log ( medicine_id,  old_price, new_price, change_type, difference_amount  )
            VALUES (OLD.medicine_id,OLD.price, NEW.price,'TĂNG GIÁ', NEW.price - OLD.price);
            
        ELSEIF NEW.price < OLD.price THEN

            INSERT INTO Price_Changes_Log ( medicine_id, old_price, new_price,change_type,difference_amount  )
            VALUES (OLD.medicine_id,OLD.price,NEW.price,'GIẢM GIÁ', OLD.price - NEW.price);
        END IF;
    END IF;
END //
DELIMITER ;

-- kiem thu 1
UPDATE Medicines
SET price = 18000
WHERE medicine_id = 1;

-- kiem thu 2
UPDATE Medicines
SET price = 30000
WHERE medicine_id = 2;

-- kiem thu 3+
UPDATE Medicines
SET stock_quantity = 500
WHERE medicine_id = 3;

-- kiem thu 4
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;