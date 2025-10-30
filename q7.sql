'''Q7. Consider the following tables. a) Account (Acc No, Acc Name, Balance) Transaction (Trans id, Acc No, Amount, Trans Date) b) Write a PL/SQL procedure to implements a “safe” withdrawal operation, that permits a withdrawal operation, that permits a withdrawal if there are sufficient funds in the account to cover it. c) Create a trigger to maintain balance Rs. 1000 if balance is <1000, a fine of Rs. 50 is to be charged at the time of first transaction of every month. When the balance becomes zero disable the account with a warning. d) Write a PL/SQL procedure to credit the account with 4% interest for the balance amount. This can be done during the first transaction of every month. e) List the name of account which has got entry in both account table and transaction table. f) Check the account balance and retrieve the account with maximum amount as balance.'''



-- a) Create Tables
-------------------------------------------------------
CREATE TABLE Account (
    acc_no     VARCHAR2(10) PRIMARY KEY,
    acc_name   VARCHAR2(20),
    balance    NUMBER(10,2),
    status     VARCHAR2(10) DEFAULT 'ACTIVE'
);

CREATE TABLE Transaction (
    trans_id   VARCHAR2(10) PRIMARY KEY,
    acc_no     VARCHAR2(10),
    amount     NUMBER(10,2),
    trans_date DATE,
    FOREIGN KEY (acc_no) REFERENCES Account(acc_no)
);

-------------------------------------------------------
-- Insert Sample Data
-------------------------------------------------------
INSERT INTO Account VALUES ('A001', 'Anu', 1500, 'ACTIVE');
INSERT INTO Account VALUES ('A002', 'Binu', 900,  'ACTIVE');
INSERT INTO Account VALUES ('A003', 'Chinu', 3000, 'ACTIVE');
INSERT INTO Account VALUES ('A004', 'Dinu',  100,  'ACTIVE');

COMMIT;

-------------------------------------------------------
-- (b) Procedure for Safe Withdrawal
--    → Withdraw only if balance >= amount
-------------------------------------------------------
CREATE OR REPLACE PROCEDURE safe_withdraw(
    p_accno IN VARCHAR2,
    p_amount IN NUMBER
)
AS
    v_balance NUMBER;
BEGIN
    SELECT balance INTO v_balance FROM Account WHERE acc_no = p_accno;

    IF v_balance >= p_amount THEN
        UPDATE Account
        SET balance = balance - p_amount
        WHERE acc_no = p_accno;

        INSERT INTO Transaction VALUES (
            'T' || TO_CHAR(SYSDATE, 'DDMMSS'),
            p_accno,
            p_amount,
            SYSDATE
        );

        DBMS_OUTPUT.PUT_LINE('Withdrawal successful!');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Insufficient balance. Withdrawal denied.');
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Account not found.');
END;
/

-------------------------------------------------------
-- (c) Trigger to Maintain Minimum Balance and Fine
--   → If balance < 1000, charge Rs.50 fine
--   → If balance = 0, disable account
-------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_min_balance
AFTER INSERT ON Transaction
FOR EACH ROW
DECLARE
    v_balance NUMBER;
BEGIN
    SELECT balance INTO v_balance FROM Account WHERE acc_no = :NEW.acc_no;

    IF v_balance < 1000 THEN
        UPDATE Account
        SET balance = balance - 50
        WHERE acc_no = :NEW.acc_no;

        DBMS_OUTPUT.PUT_LINE('Fine of Rs.50 charged for low balance.');
    END IF;

    SELECT balance INTO v_balance FROM Account WHERE acc_no = :NEW.acc_no;
    IF v_balance <= 0 THEN
        UPDATE Account
        SET status = 'DISABLED'
        WHERE acc_no = :NEW.acc_no;
        DBMS_OUTPUT.PUT_LINE('Account disabled: Balance reached zero.');
    END IF;
END;
/

-------------------------------------------------------
-- (d) Procedure to Credit 4% Interest to All Accounts
--   → Interest = 4% of current balance
-------------------------------------------------------
CREATE OR REPLACE PROCEDURE credit_interest
AS
BEGIN
    UPDATE Account
    SET balance = balance + (balance * 0.04);

    DBMS_OUTPUT.PUT_LINE('Interest credited successfully (4%).');
END;
/

-------------------------------------------------------
-- (e) List accounts that appear in both tables
-------------------------------------------------------
SELECT a.acc_no, a.acc_name
FROM Account a
JOIN Transaction t
ON a.acc_no = t.acc_no;

-------------------------------------------------------
-- (f) Find account with maximum balance
-------------------------------------------------------
SELECT acc_no, acc_name, balance
FROM Account
WHERE balance = (SELECT MAX(balance) FROM Account);
/

-------------------------------------------------------
-- Test the Safe Withdrawal Procedure
-------------------------------------------------------
SET SERVEROUTPUT ON;
BEGIN
    safe_withdraw('A001', 700);
    safe_withdraw('A002', 200);
    safe_withdraw('A004', 100);
END;
/

-- Check the updated account table
SELECT * FROM Account;
SELECT * FROM Transaction;
