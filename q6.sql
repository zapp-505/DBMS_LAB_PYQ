'''Q6. Create a table medicine a) (med id, med name, expiry year, quantity, unit price) and insert 5 rows. b) Create view of table with (med id, med name). c) Display last date of this month (RDBMS) (30-04-2022). d) Remove “OR” from word “ORACLE”. e) PL/SQL to store even and odd numbers from 1 to 20 to tables even and odd respectively. f) Replace all t’s in the word “Muthoot”. g) Based on the table medicine, create a cursor which decrease the unit price of all medicines which will expire in 2022 by 50% and increase the unit price of other medicines by 25%.Cursor must insert the details of all medicines that are going to expire by 2022 into a table medicine expiry soon (med id, med name).'''

------------------------------------------------------
-- (a) Create table and insert 5 rows
------------------------------------------------------
CREATE TABLE medicine (
    med_id      VARCHAR2(10) PRIMARY KEY,
    med_name    VARCHAR2(30),
    expiry_year NUMBER,
    quantity    NUMBER,
    unit_price  NUMBER(8,2)
);

INSERT INTO medicine VALUES ('M001', 'Paracetamol', 2022, 100, 25);
INSERT INTO medicine VALUES ('M002', 'Crosin', 2023, 80, 30);
INSERT INTO medicine VALUES ('M003', 'Dolo', 2024, 150, 40);
INSERT INTO medicine VALUES ('M004', 'Amoxicillin', 2022, 60, 55);
INSERT INTO medicine VALUES ('M005', 'Azithromycin', 2025, 120, 65);

COMMIT;


------------------------------------------------------
-- (b) Create a view with (med_id, med_name)
------------------------------------------------------
CREATE OR REPLACE VIEW view_medicine AS
SELECT med_id, med_name FROM medicine;


------------------------------------------------------
-- (c) Display last date of this month (30-04-2022)
------------------------------------------------------
SELECT LAST_DAY(TO_DATE('25-04-2022', 'DD-MM-YYYY')) AS last_date
FROM dual;


------------------------------------------------------
-- (d) Remove 'OR' from the word 'ORACLE'
------------------------------------------------------
SELECT REPLACE('ORACLE', 'OR', '') AS removed_text
FROM dual;


------------------------------------------------------
-- (e) PL/SQL block to store even and odd numbers 
--     from 1 to 20 into tables 'even' and 'odd'
------------------------------------------------------
CREATE TABLE even (num NUMBER);
CREATE TABLE odd  (num NUMBER);

DECLARE
    i NUMBER;
BEGIN
    FOR i IN 1..20 LOOP
        IF MOD(i,2) = 0 THEN
            INSERT INTO even VALUES(i);
        ELSE
            INSERT INTO odd VALUES(i);
        END IF;
    END LOOP;
    COMMIT;
END;
/
------------------------------------------------------


------------------------------------------------------
-- (f) Replace all t’s in the word “Muthoot”
------------------------------------------------------
SELECT REPLACE('Muthoot', 't', '') AS replaced_word
FROM dual;


------------------------------------------------------
-- (g) Cursor to decrease price by 50% for 2022-expiring
--     medicines and increase others by 25%.
--     Expiring ones are added to table medicine_expiry_soon
------------------------------------------------------
CREATE TABLE medicine_expiry_soon (
    med_id   VARCHAR2(10),
    med_name VARCHAR2(30)
);

DECLARE
    CURSOR c1 IS
        SELECT med_id, med_name, expiry_year, unit_price
        FROM medicine;
BEGIN
    FOR r IN c1 LOOP
        IF r.expiry_year = 2022 THEN
            UPDATE medicine 
            SET unit_price = unit_price * 0.5 
            WHERE med_id = r.med_id;

            INSERT INTO medicine_expiry_soon VALUES (r.med_id, r.med_name);
        ELSE
            UPDATE medicine 
            SET unit_price = unit_price * 1.25 
            WHERE med_id = r.med_id;
        END IF;
    END LOOP;
    COMMIT;
END;
/
------------------------------------------------------

