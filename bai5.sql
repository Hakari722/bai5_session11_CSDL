CREATE DATABASE Hospital_Bed_Management;
USE Hospital_Bed_Management;

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT,
    is_occupied BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (dept_id)
        REFERENCES Departments(dept_id)
);

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    current_bed_id INT,
    status VARCHAR(20),
    FOREIGN KEY (current_bed_id)
        REFERENCES Beds(bed_id)
);

INSERT INTO Departments
(dept_id, dept_name)
VALUES
(1, 'Emergency'),
(2, 'ICU'),
(3, 'Cardiology');

INSERT INTO Beds
(bed_id, dept_id, is_occupied)
VALUES
(101, 1, TRUE),
(102, 1, FALSE),
(201, 2, TRUE),
(202, 2, FALSE),
(301, 3, TRUE);

INSERT INTO Patients
(patient_id, full_name, current_bed_id, status)
VALUES
(1, 'Minh Thu', 101, 'Active'),
(2, 'Hong Van', 201, 'Completed'),
(3, 'Cao Cuong', 301, 'Active');


DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN

    SELECT bed_id
    INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id
      AND is_occupied = FALSE
    LIMIT 1;

END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE TransferPatientBed(
    IN p_patient_id INT,
    IN p_new_dept_id INT,
    OUT p_new_bed_id INT,
    OUT p_message VARCHAR(200)
)
BEGIN

    DECLARE v_old_bed_id INT;
    DECLARE v_patient_status VARCHAR(20);
    DECLARE v_dept_name VARCHAR(100);
    DECLARE v_dept_count INT;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_dept_count
    FROM Departments
    WHERE dept_id = p_new_dept_id;

    IF v_dept_count = 0 THEN

        SET p_new_bed_id = NULL;
        SET p_message = 'Tu choi: Dept_ID khong ton tai';

        ROLLBACK;

    ELSE

        SELECT dept_name
        INTO v_dept_name
        FROM Departments
        WHERE dept_id = p_new_dept_id;

        SELECT current_bed_id, status
        INTO v_old_bed_id, v_patient_status
        FROM Patients
        WHERE patient_id = p_patient_id;

        IF v_patient_status = 'Completed' THEN

            SET p_new_bed_id = NULL;
            SET p_message = 'Tu choi: Benh nhan da xuat vien';

            ROLLBACK;

        ELSE

            CALL FindAvailableBed(
                p_new_dept_id,
                p_new_bed_id
            );

            IF p_new_bed_id IS NULL THEN

                SET p_message =
                CONCAT(
                    'Tu choi: Khoa ',
                    v_dept_name,
                    ' da het giuong'
                );

                ROLLBACK;

            ELSE

                UPDATE Beds
                SET is_occupied = FALSE
                WHERE bed_id = v_old_bed_id;

                UPDATE Patients
                SET current_bed_id = p_new_bed_id
                WHERE patient_id = p_patient_id;

                UPDATE Beds
                SET is_occupied = TRUE
                WHERE bed_id = p_new_bed_id;

                SET p_message =
                'Chuyen giuong thanh cong';

                COMMIT;

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;

CALL TransferPatientBed(
    1,
    2,
    @new_bed_id,
    @message
);

SELECT
    @new_bed_id AS New_Bed_ID,
    @message AS Message;
    
CALL TransferPatientBed(
    1,
    3,
    @new_bed_id,
    @message
);

SELECT
    @new_bed_id AS New_Bed_ID,
    @message AS Message;
    
CALL TransferPatientBed(
    2,
    1,
    @new_bed_id,
    @message
);

SELECT
    @new_bed_id AS New_Bed_ID,
    @message AS Message;
    
CALL TransferPatientBed(
    1,
    99,
    @new_bed_id,
    @message
);

SELECT
    @new_bed_id AS New_Bed_ID,
    @message AS Message;