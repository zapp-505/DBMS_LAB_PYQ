'''Q4. Consider the following tables
a) SUPPLIERS (SuppNo, SName, SAddress, SCity, SState, SPhone, SBalance)
ORDERS (OrdNo, OrdDate, OrdSuppNo, OrdPartNo, OrdQty)

PARTS (PartNo, PName, Qty, Price)
b) Create a trigger to ensure that supplier ‘S002’ is not to be given orders larger than 100
units of any part.
c) Display and list the PARTS table (PartNo, PName, Qty) based on price using right
outer join.
d) Remove the field SState from SUPPLIERS table and update the field SName to
SuppName.
e) Create a package that contains a procedure to update stock. The procedure will
increment the available count of OrdQty. The inputs to procedure are the OrdNo,
OrdQty and increment required in the count for that OrdQty.'''

-- Q4. SUPPLIERS, ORDERS, PARTS TABLES

-- a) Create the tables
CREATE TABLE SUPPLIERS (
    SuppNo     VARCHAR2(5) PRIMARY KEY,
    SName      VARCHAR2(30),
    SAddress   VARCHAR2(50),
    SCity      VARCHAR2(20),
    SState     VARCHAR2(20),
    SPhone     VARCHAR2(15),
    SBalance   NUMBER(10,2)
);

CREATE TABLE PARTS (
    PartNo     VARCHAR2(5) PRIMARY KEY,
    PName      VARCHAR2(30),
    Qty        NUMBER(5),
    Price      NUMBER(10,2)
);

CREATE TABLE ORDERS (
    OrdNo      VARCHAR2(5) PRIMARY KEY,
    OrdDate    DATE,
    OrdSuppNo  VARCHAR2(5) REFERENCES SUPPLIERS(SuppNo),
    OrdPartNo  VARCHAR2(5) REFERENCES PARTS(PartNo),
    OrdQty     NUMBER(5)
);

-- b) Create a trigger to ensure that supplier ‘S002’ is not to be given
-- orders larger than 100 units of any part.

CREATE OR REPLACE TRIGGER check_order_limit
BEFORE INSERT OR UPDATE ON ORDERS
FOR EACH ROW
BEGIN
    IF :NEW.OrdSuppNo = 'S002' AND :NEW.OrdQty > 100 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Supplier S002 cannot receive orders larger than 100 units.');
    END IF;
END;
/

-- c) Display and list the PARTS table (PartNo, PName, Qty)
-- based on price using RIGHT OUTER JOIN

SELECT p.PartNo, p.PName, p.Qty, p.Price, o.OrdNo
FROM ORDERS o
RIGHT OUTER JOIN PARTS p
ON o.OrdPartNo = p.PartNo
ORDER BY p.Price;

-- d) Remove the field SState from SUPPLIERS table
ALTER TABLE SUPPLIERS DROP COLUMN SState;

-- Update the field SName to SuppName
ALTER TABLE SUPPLIERS RENAME COLUMN SName TO SuppName;

-- e) Create a package that contains a procedure to update stock.
-- The procedure will increment the available count of OrdQty.
-- Inputs: OrdNo, OrdQty, and increment required.

CREATE OR REPLACE PACKAGE stock_update_pkg AS
    PROCEDURE update_stock(p_ordno IN VARCHAR2, p_incr IN NUMBER);
END stock_update_pkg;
/

CREATE OR REPLACE PACKAGE BODY stock_update_pkg AS
    PROCEDURE update_stock(p_ordno IN VARCHAR2, p_incr IN NUMBER) IS
    BEGIN
        UPDATE ORDERS
        SET OrdQty = OrdQty + p_incr
        WHERE OrdNo = p_ordno;
        DBMS_OUTPUT.PUT_LINE('Stock updated successfully for order ' || p_ordno);
    END update_stock;
END stock_update_pkg;
/

-- Example Execution:
-- EXEC stock_update_pkg.update_stock('O001', 10);
