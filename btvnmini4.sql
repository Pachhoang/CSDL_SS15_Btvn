DROP DATABASE IF EXISTS ArmyManagement;
CREATE DATABASE ArmyManagement;
USE ArmyManagement;

CREATE TABLE Units (
	unit_id INT PRIMARY KEY,
    unit_name VARCHAR(150) NOT NULL,
    location VARCHAR(50) NOT NULL,
    commander_name VARCHAR(50) NOT NULL
);

CREATE TABLE Soldiers (
	soldier_id INT PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    rank_level VARCHAR(20),
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    unit_id INT,
    FOREIGN KEY (unit_id) REFERENCES Units(unit_id),
    birth_date DATETIME
);

CREATE TABLE Missions (
	mission_id INT PRIMARY KEY AUTO_INCREMENT,
    mission_name VARCHAR(200) NOT NULL,
    start_date DATE,
    budget DECIMAL(15, 2) CHECK (budget > 0),
    status ENUM('Planned', 'Ongoing', 'Completed') DEFAULT 'Planned' 
);

CREATE TABLE Assignments (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    soldier_id INT,
    mission_id INT,
    role VARCHAR(100),
    assigned_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (soldier_id) REFERENCES Soldiers(soldier_id) ON DELETE CASCADE,
    FOREIGN KEY (mission_id) REFERENCES Missions(mission_id) ON DELETE CASCADE
);

CREATE TABLE Training_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    soldier_id INT,
    activity_name VARCHAR(200) NOT NULL,
    result_score DECIMAL(4, 2) DEFAULT 5.0 CHECK (result_score BETWEEN 0.0 AND 10.0),
    log_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (soldier_id) REFERENCES Soldiers(soldier_id) ON DELETE CASCADE
);

INSERT INTO Units VALUES 
(1, 'Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
(2, 'Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
(3, 'Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
(4, 'Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
(5, 'Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');

INSERT INTO Soldiers VALUES
(101, 'Nguyễn Văn Quyết', 'Thượng úy', '090111222', 1, '1995-05-15'),
(102, 'Trần Minh Chiến', 'Trung úy', '090333444', 1, '1998-11-20'),
(103, 'Lê Hồng Anh', 'Thiếu tá', '091555666', 2, '1985-02-10'),
(104, 'Phạm Đức Thắng', 'Thượng úy', '098777888', 3, '2001-07-25'),
(105, 'Hoàng Phi Hổ', 'Binh nhất', '097999000', 5, '2003-12-30');

INSERT INTO Missions VALUES 
(501, 'Chiến dịch Xanh', '2024-01-01', 400000000, 'Ongoing'),
(502, 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
(503, 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
(504, 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
(505, 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');

INSERT INTO Assignments VALUES
(1, 101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
(2, 102, 501, 'Trinh sát', '2024-01-01'),
(3, 103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
(4, 104, 504, 'Pháo thủ', '2024-03-20'),
(5, 105, 505, 'Tuần tra viên', '2024-02-15');

INSERT INTO Training_Log VALUES
(1, 101, 'Bắn súng AK47', 9.5, '2024-01-10'),
(2, 102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
(3, 103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
(4, 104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
(5, 105, 'Bơi sinh tồn', 7.0, '2024-03-01');

UPDATE Missions SET budget=budget * 1.15
WHERE status = 'Ongoing' AND  budget < 500000000;

DELETE FROM Training_Log 
WHERE result_score < 3.0 AND log_date < '2024-01-01';

SELECT full_name, rank_level, unit_id FROM Soldiers
WHERE rank_level = "Thượng úy" OR unit_id = 1 ;

SELECT * FROM Missions
WHERE budget BETWEEN 100000000 AND 500000000 AND mission_name LIKE "Chiến dịch%";

SELECT * FROM Soldiers 
ORDER BY birth_date ASC
LIMIT 3 OFFSET 2;

SELECT s.full_name, u.unit_name, m.mission_name, a.role FROM Assignments as a
JOIN Soldiers as s
ON s.soldier_id = a.soldier_id
JOIN Units AS u
ON s.unit_id = u.unit_id
JOIN  Missions
ON m. mission_id = a. mission_id;

SELECT s.*, AVG(result_score) AS diem_trung_binh FROM Training_Log AS t
JOIN Soldiers As s 
ON s.soldier_id = t.soldier_id
GROUP BY s.soldier_id
ORDER BY AVG(result_score) ASC
LIMIT 1;

CREATE INDEX idx_soldier_info ON Soldiers(full_name, rank_level);

CREATE VIEW vw_UnitSummary AS
SELECT 
    u.unit_name,
    COUNT(DISTINCT s.soldier_id) AS total_soldiers,
    COUNT(DISTINCT a.mission_id) AS total_missions
FROM Units u
LEFT JOIN Soldiers s
    ON u.unit_id = s.unit_id
LEFT JOIN Assignments a
    ON s.soldier_id = a.soldier_id
GROUP BY u.unit_id, u.unit_name;

DELIMITER //

CREATE TRIGGER trg_mission_completed
AFTER UPDATE ON Missions
FOR EACH ROW
BEGIN

    IF NEW.status = 'Completed'
       AND OLD.status <> 'Completed' THEN

        INSERT INTO Training_Log(soldier_id, activity_name, result_score)

        SELECT 
            soldier_id,
            'Mission Accomplished',
            10.0
        FROM Assignments
        WHERE mission_id = NEW.mission_id;

    END IF;

END //

DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_default_rank
BEFORE INSERT ON Soldiers
FOR EACH ROW
BEGIN

    IF NEW.rank_level IS NULL
       OR NEW.rank_level = '' THEN

        SET NEW.rank_level = 'Binh nhì';

    END IF;

END //

DELIMITER ;

-- 13. Stored Procedure đánh giá quân nhân
DELIMITER //

CREATE PROCEDURE EvaluateSoldier(
    IN p_soldier_id INT
)
BEGIN

    DECLARE avg_score DECIMAL(4,2);

    SELECT AVG(result_score)
    INTO avg_score
    FROM Training_Log
    WHERE soldier_id = p_soldier_id;

    IF avg_score > 8.0 THEN
        SELECT 'Excellent' AS result;

    ELSEIF avg_score >= 5.0 THEN
        SELECT 'Good' AS result;

    ELSE
        SELECT 'Need Training' AS result;

    END IF;

END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE TransferSoldier(
    IN p_soldier_id INT,
    IN p_new_unit_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Transfer Failed' AS message;
    END;

    START TRANSACTION;

    UPDATE Soldiers
    SET unit_id = p_new_unit_id
    WHERE soldier_id = p_soldier_id;

    INSERT INTO Training_Log(
        soldier_id,
        activity_name,
        result_score
    )
    VALUES(
        p_soldier_id,
        CONCAT('Transferred to unit ', p_new_unit_id),
        5.0
    );

    COMMIT;

    SELECT 'Transfer Success' AS message;

END //

DELIMITER ;

