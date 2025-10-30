'''Q5. Create a table medicine a) (med id, med name, expiry year, quantity, unit price) and insert 5 rows. b) Add a constraint to ensure that the default value of quantity in units is 0. c) Find the length of the string “Application” (RDBMS). d) Display the date of next Monday 25-04-22 (RDBMS). e) Display the distinct medicine names to which medicine belongs. f) Replace all a’s in the word “Malayalam”. g) Based on the table medicine, create a cursor which updates the unit price of all medicines which will expire in 2022 by 50% and increase the unit price of other medicines by 25%.Cursor must insert the details of all medicines that are going to expire by 2022 into a table medicine expiry soon (med id, med name).'''


-- a) Create the table medicine
CREATE TABLE medicine (
    med_id       VARCHAR2(5) PRIMARY KEY,
    med_name     VARCHAR2(30),
    expiry_year  NUMBER(4),
    quantity     NUMBER(5) DEFAULT 0,   -- b) default constraint added here
    unit_price   NUMBER(10,2)
);

-- Insert 5 rows
INSERT INTO medicine VALUES ('M001', 'Paracetamol', 2022, 50, 25.00);
INSERT INTO medicine VALUES ('M002', 'Amoxicillin', 2023, 100, 50.00);
INSERT INTO medicine VALUES ('M003', 'Cetirizine', 2022, 30, 20.00);
INSERT INTO medicine VALUES ('M004', 'Dolo650', 2024, 75, 40.00);
INSERT INTO medicine VALUES ('M005', 'Metformin', 2025, 60, 35.00);

COMMIT;

-----------------------------------------------------------
-- c) Find the length of the string “Application”
-----------------------------------------------------------
SELECT LENGTH('Application') AS String_Length FROM DUAL;

-----------------------------------------------------------
-- d) Display the date of next Monday after 25-04-22
-----------------------------------------------------------
SELECT NEXT_DAY(TO_DATE('25-04-2022', 'DD-MM-YYYY'), 'MONDAY') AS Next_Monday FROM DUAL;

-----------------------------------------------------------
-- e) Display distinct medicine names
-----------------------------------------------------------
SELECT DISTINCT med_name FROM medicine;

-----------------------------------------------------------
-- f) Replace all 'a's in the word “Malayalam”
-----------------------------------------------------------
SELECT REPLACE('Malayalam', 'a', '*') AS Replaced_Word FROM DUAL;

-----------------------------------------------------------
-- g) Create a cursor to update prices and insert expiring medicines
-----------------------------------------------------------

-- Step 1: Create the table to store expiring medicines
CREATE TABLE medicine_expiry_soon (
    med_id     VARCHAR2(5),
    med_name   VARCHAR2(30)
);

-- Step 2: Create a PL/SQL block with cursor
DECLARE
    CURSOR med_cur IS
        SELECT med_id, med_name, expiry_year, unit_price
        FROM medicine;
    
    v_id    medicine.med_id%TYPE;
    v_name  medicine.med_name%TYPE;
    v_year  medicine.expiry_year%TYPE;
    v_price medicine.unit_price%TYPE;

BEGIN
    OPEN med_cur;
    LOOP
        FETCH med_cur INTO v_id, v_name, v_year, v_price;
        EXIT WHEN med_cur%NOTFOUND;
        
        IF v_year = 2022 THEN
            -- Reduce price by 50% and record in expiry_soon table
            UPDATE medicine
            SET unit_price = unit_price * 0.5
            WHERE med_id = v_id;

            INSERT INTO medicine_expiry_soon VALUES (v_id, v_name);
        ELSE
            -- Increase price by 25% for others
            UPDATE medicine
            SET unit_price = unit_price * 1.25
            WHERE med_id = v_id;
        END IF;
    END LOOP;
    CLOSE med_cur;

    DBMS_OUTPUT.PUT_LINE('Medicine prices updated successfully!');
END;
/

-- Display updated data
SELECT * FROM medicine;
SELECT * FROM medicine_expiry_soon;
