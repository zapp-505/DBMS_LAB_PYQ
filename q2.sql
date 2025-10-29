'''Q2. Create a Table library
a) (book name, book id, author, unit price, edition)
b) Add a column “cost” to the library table. The data type is float.
c) Create a foreign key constraint on book name and author of library table.
d) Develop a function that returns the no of copies available of a given book whose
name will be given as input to a function.
e) Create a table book borrow (borrow id, student id, book id, date of borrow).
Create a trigger that will decrement the book count (in the table library) by one when
a new tuple is inserted into the table book borrow. The trigger ensures that book count
does not go below 1. The trigger thus ensures that a minimum of one copy of the book
is always available to library for reference.'''

CREATE TABLE library (
    book_id    VARCHAR2(10) PRIMARY KEY,
    book_name  VARCHAR2(50),
    author     VARCHAR2(30),
    unit_price NUMBER(8,2),
    edition    NUMBER,
    b_count number
    );
alter table library add (cost float);

CREATE TABLE book_ref (
    book_name VARCHAR2(50),
    author    VARCHAR2(30),
    PRIMARY KEY (book_name, author)
);

alter table library add constraint fk_book_ref foreign KEY(book_name,author) references book_ref(book_name,author);

CREATE OR REPLACE FUNCTION fn_bookcount(p_name VARCHAR2) 
RETURN NUMBER 
AS 
    b NUMBER;
BEGIN
    SELECT COUNT(*) INTO b FROM library WHERE book_name = p_name;
    RETURN b;
END fn_bookcount;
/




CREATE TABLE book_borrow (
    borrow_id   VARCHAR2(10) PRIMARY KEY,
    student_id  VARCHAR2(10),
    book_id     VARCHAR2(10),
    date_of_borrow DATE
);


CREATE OR REPLACE TRIGGER trg_decrement_count
AFTER INSERT ON book_borrow
FOR EACH ROW
DECLARE 
    v_count NUMBER;
BEGIN
    SELECT b_count INTO v_count 
    FROM library 
    WHERE book_id = :NEW.book_id;

    IF v_count <= 1 THEN
        RAISE_APPLICATION_ERROR(-20001, 'At least one copy must remain in the library');
    ELSE
        UPDATE library 
        SET b_count = b_count - 1 
        WHERE book_id = :NEW.book_id;
    END IF;
END;
/
INSERT INTO book_ref VALUES ('Harry Potter', 'J.K. Rowling');
INSERT INTO library VALUES ('B001', 'Harry Potter', 'J.K. Rowling', 550, 5, 3, 0.0);



SET SERVEROUTPUT ON;
DECLARE
    n NUMBER;
BEGIN
    n := fn_bookcount('Harry Potter');
    DBMS_OUTPUT.PUT_LINE('Number of copies available: ' || n);
END;
/
