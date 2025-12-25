/*====================
LIBRARY MANAGEMENT SYSTEM
======================

Domain: Education / Institution
Features
Book issue & return
Fine calculation
Member management
Availability check
Overdue report
PL/SQL Concepts Used
Procedures (issue/return book)
Functions (fine calculation)
Triggers (auto fine update)
Cursors (overdue list)
Packages
Tables
books
members
issue_return
==========================================================*/


/*========================
1. TABLE CREATION
========================*/

CREATE TABLE books (
    book_id     NUMBER PRIMARY KEY,
    book_title  VARCHAR2(100),
    author      VARCHAR2(100),
    available   VARCHAR2(5) DEFAULT 'YES'
);

CREATE TABLE members (
    member_id   NUMBER PRIMARY KEY,
    member_name VARCHAR2(100),
    join_date   DATE DEFAULT SYSDATE
);

CREATE TABLE issue_return (
    issue_id     NUMBER PRIMARY KEY,
    book_id      NUMBER,
    member_id    NUMBER,
    issue_date   DATE,
    return_date  DATE,
    fine_amount  NUMBER(10,2),
    CONSTRAINT fk_book
        FOREIGN KEY (book_id) REFERENCES books(book_id),
    CONSTRAINT fk_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
);


/*========================
2. SEQUENCES
========================*/

CREATE SEQUENCE book_seq   START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE member_seq START WITH 101 INCREMENT BY 1;
CREATE SEQUENCE issue_seq  START WITH 1001 INCREMENT BY 1;


/*========================
3. FINE CALCULATION FUNCTION
========================*/

CREATE OR REPLACE FUNCTION calculate_fine (
    p_issue_date  IN DATE,
    p_return_date IN DATE
)
RETURN NUMBER
IS
    v_days NUMBER;
BEGIN
    v_days := p_return_date - p_issue_date;

    IF v_days > 7 THEN
        RETURN (v_days - 7) * 500;   -- Rs.500 per day after 7 days
    ELSE
        RETURN 0;
    END IF;
END;
/
    

/*========================
4. PACKAGE SPECIFICATION
========================*/

CREATE OR REPLACE PACKAGE library_pkg AS
    PROCEDURE issue_book (
        p_book_id   IN NUMBER,
        p_member_id IN NUMBER
    );

    PROCEDURE return_book (
        p_issue_id IN NUMBER
    );

    PROCEDURE overdue_report;
END library_pkg;
/
    

/*========================
5. PACKAGE BODY
========================*/

CREATE OR REPLACE PACKAGE BODY library_pkg AS

    PROCEDURE issue_book (
        p_book_id   IN NUMBER,
        p_member_id IN NUMBER
    )
    IS
        v_available VARCHAR2(5);
    BEGIN
        SELECT available
        INTO v_available
        FROM books
        WHERE book_id = p_book_id;

        IF v_available = 'NO' THEN
            DBMS_OUTPUT.PUT_LINE('Book is not available');
            RETURN;
        END IF;

        INSERT INTO issue_return
        VALUES (
            issue_seq.NEXTVAL,
            p_book_id,
            p_member_id,
            SYSDATE,
            NULL,
            0
        );

        UPDATE books
        SET available = 'NO'
        WHERE book_id = p_book_id;

        COMMIT;
    END issue_book;


    PROCEDURE return_book (
        p_issue_id IN NUMBER
    )
    IS
        v_issue_date DATE;
        v_book_id    NUMBER;
        v_fine       NUMBER;
    BEGIN
        SELECT issue_date, book_id
        INTO v_issue_date, v_book_id
        FROM issue_return
        WHERE issue_id = p_issue_id;

        v_fine := calculate_fine(v_issue_date, SYSDATE);

        UPDATE issue_return
        SET return_date = SYSDATE,
            fine_amount = v_fine
        WHERE issue_id = p_issue_id;

        UPDATE books
        SET available = 'YES'
        WHERE book_id = v_book_id;

        COMMIT;
    END return_book;


    PROCEDURE overdue_report
    IS
        CURSOR c_overdue IS
            SELECT m.member_name, b.book_title, i.issue_date
            FROM issue_return i
            JOIN members m ON i.member_id = m.member_id
            JOIN books b ON i.book_id = b.book_id
            WHERE i.return_date IS NULL
              AND SYSDATE - i.issue_date > 7;

        v_name  members.member_name%TYPE;
        v_book  books.book_title%TYPE;
        v_date  DATE;
    BEGIN
        OPEN c_overdue;
        LOOP
            FETCH c_overdue INTO v_name, v_book, v_date;
            EXIT WHEN c_overdue%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE(
                'Member: ' || v_name ||
                ' | Book: ' || v_book ||
                ' | Issued On: ' || v_date
            );
        END LOOP;
        CLOSE c_overdue;
    END overdue_report;

END library_pkg;
/
    

/*========================
6. TRIGGER – AUTO FINE UPDATE
========================*/

CREATE OR REPLACE TRIGGER trg_auto_fine
BEFORE UPDATE OF return_date ON issue_return
FOR EACH ROW
BEGIN
    :NEW.fine_amount :=
        calculate_fine(:OLD.issue_date, :NEW.return_date);
END;
/
    

/*========================
7. TESTING SECTION
========================*/

-- Insert books
INSERT INTO books VALUES (book_seq.NEXTVAL, 'Java Programming', 'James Gosling', 'YES');

-- Insert member
INSERT INTO members VALUES (member_seq.NEXTVAL, 'Ankit Sharma', SYSDATE);

COMMIT;

-- Issue book
EXEC library_pkg.issue_book(1, 101);

-- Return book
EXEC library_pkg.return_book(1001);

-- Overdue report
EXEC library_pkg.overdue_report;


