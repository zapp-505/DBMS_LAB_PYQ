'''Q3. Create a table library
a) (bid, bname, total count, unit price, edition)
b) List all books whose name starts with ‘s’ or ‘m’.
c) Update the field bname to bookname.
d) Remove the bookname having cost more than Rs. 500.
e) Create a package that contains a procedure to update stock. The procedure will
increment the available count of a book. The inputs to the procedure are the book id
and the increment required in the count for that book.
f) Display and list the bid, bname, total count, details of library based on author using
right outer join.'''

CREATE TABLE library (
    bid         VARCHAR2(10) PRIMARY KEY,
    bname       VARCHAR2(50),
    author      VARCHAR2(30),
    total_count NUMBER,
    unit_price  NUMBER(8,2),
    edition     NUMBER
);

select * from books where lower(bname) like 'm%' or lower(bname) like 's%';

alter table library rename column bname to bookname;

delete from library where unit_price>500;

create or replace package pkg_library as 
update_stock(p_bid IN VARCHAR2, p_increment IN NUMBER);
end pkg_library;
/

CREATE OR REPLACE PACKAGE BODY pkg_library AS
    PROCEDURE update_stock(p_bid IN VARCHAR2, p_increment IN NUMBER) IS
    BEGIN
        UPDATE library
        SET total_count = total_count + p_increment
        WHERE bid = p_bid;

        IF SQL%ROWCOUNT = 0 THEN
            DBMS_OUTPUT.PUT_LINE('No book found with ID: ' || p_bid);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Stock updated successfully for book ID: ' || p_bid);
        END IF;
    END update_stock;
END pkg_library;
/

SET SERVEROUTPUT ON;
BEGIN
    pkg_library.update_stock('B002', 3);
END;
/


CREATE TABLE author_details (
    author VARCHAR2(30),
    country VARCHAR2(30)
);
INSERT INTO library VALUES ('B001', 'Sherlock Holmes', 'Arthur Conan Doyle', 5, 450, 3);
INSERT INTO library VALUES ('B002', 'Matilda', 'Roald Dahl', 7, 320, 2);
INSERT INTO library VALUES ('B003', 'Moby Dick', 'Herman Melville', 4, 600, 1);
INSERT INTO author_details VALUES ('Arthur Conan Doyle', 'UK');
INSERT INTO author_details VALUES ('Roald Dahl', 'UK');
INSERT INTO author_details VALUES ('Herman Melville', 'USA');

SELECT 
    l.bid,
    l.bookname,
    l.total_count,
    l.unit_price,
    l.edition,
    a.author,
    a.country
FROM library l
RIGHT OUTER JOIN author_details a
ON l.author = a.author;

