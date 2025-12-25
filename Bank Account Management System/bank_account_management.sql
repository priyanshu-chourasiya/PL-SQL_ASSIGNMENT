/*=============
BANK ACCOUNT MANAGEMENT SYSTEM
===============

Domain: Banking
Features
Create customer and account
Deposit & withdraw money
Balance inquiry
Transaction history
Insufficient balance handling
PL/SQL Concepts Used
Stored procedures (deposit, withdraw)
Functions (get balance)
Triggers (auto-update balance, log transactions)
Exception handling
Sequences
Tables
customers
accounts
transactions
==========================================================*/


/*========================
1. TABLE CREATION
========================*/

CREATE TABLE customers (
    customer_id NUMBER PRIMARY KEY,
    full_name   VARCHAR2(100) NOT NULL,
    phone       VARCHAR2(15) UNIQUE,
    email       VARCHAR2(100) UNIQUE,
    created_at  DATE DEFAULT SYSDATE
);

CREATE TABLE accounts (
    account_id   NUMBER PRIMARY KEY,
    customer_id  NUMBER NOT NULL,
    account_type VARCHAR2(20),
    balance      NUMBER(12,2) DEFAULT 0,
    status       VARCHAR2(10) DEFAULT 'ACTIVE',
    created_at   DATE DEFAULT SYSDATE,
    CONSTRAINT fk_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

CREATE TABLE transactions (
    transaction_id   NUMBER PRIMARY KEY,
    account_id       NUMBER NOT NULL,
    transaction_type VARCHAR2(10),
    amount           NUMBER(12,2),
    transaction_date DATE DEFAULT SYSDATE,
    remarks          VARCHAR2(200),
    CONSTRAINT fk_account
    FOREIGN KEY (account_id)
    REFERENCES accounts(account_id)
);


/*========================
2. SEQUENCES
========================*/

CREATE SEQUENCE customer_seq START WITH 1001 INCREMENT BY 1;
CREATE SEQUENCE account_seq  START WITH 2001 INCREMENT BY 1;
CREATE SEQUENCE txn_seq      START WITH 3001 INCREMENT BY 1;


/*========================
3. CREATE CUSTOMER & ACCOUNT
========================*/

CREATE OR REPLACE PROCEDURE create_customer_account (
    p_name         IN VARCHAR2,
    p_phone        IN VARCHAR2,
    p_email        IN VARCHAR2,
    p_account_type IN VARCHAR2
)
IS
    v_customer_id NUMBER;
    v_account_id  NUMBER;
BEGIN
    v_customer_id := customer_seq.NEXTVAL;

    INSERT INTO customers
    VALUES (v_customer_id, p_name, p_phone, p_email, SYSDATE);

    v_account_id := account_seq.NEXTVAL;

    INSERT INTO accounts
    VALUES (v_account_id, v_customer_id, p_account_type, 0, 'ACTIVE', SYSDATE);

    COMMIT;
END;
/
    

/*========================
4. DEPOSIT MONEY PROCEDURE
========================*/

CREATE OR REPLACE PROCEDURE deposit_money (
    p_account_id IN NUMBER,
    p_amount     IN NUMBER
)
BEGIN
    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions
    VALUES (
        txn_seq.NEXTVAL,
        p_account_id,
        'DEPOSIT',
        p_amount,
        SYSDATE,
        'Amount Deposited'
    );

    COMMIT;
END;
/
    

/*========================
5. WITHDRAW MONEY PROCEDURE
   (Exception Handling)
========================*/

CREATE OR REPLACE PROCEDURE withdraw_money (
    p_account_id IN NUMBER,
    p_amount     IN NUMBER
)
IS
    v_balance NUMBER;
    insufficient_balance EXCEPTION;
BEGIN
    SELECT balance
    INTO v_balance
    FROM accounts
    WHERE account_id = p_account_id;

    IF v_balance < p_amount THEN
        RAISE insufficient_balance;
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions
    VALUES (
        txn_seq.NEXTVAL,
        p_account_id,
        'WITHDRAW',
        p_amount,
        SYSDATE,
        'Amount Withdrawn'
    );

    COMMIT;

EXCEPTION
    WHEN insufficient_balance THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Insufficient Balance');
END;
/
    

/*========================
6. BALANCE INQUIRY FUNCTION
========================*/

CREATE OR REPLACE FUNCTION get_balance (
    p_account_id IN NUMBER
)
RETURN NUMBER
IS
    v_balance NUMBER;
BEGIN
    SELECT balance
    INTO v_balance
    FROM accounts
    WHERE account_id = p_account_id;

    RETURN v_balance;
END;
/
    

/*========================
7. TRIGGER (AUTO LOG)
========================*/

CREATE OR REPLACE TRIGGER trg_balance_update
AFTER UPDATE OF balance ON accounts
FOR EACH ROW
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'Balance updated for Account ID: ' || :NEW.account_id
    );
END;
/
    

/*========================
8. TESTING SECTION
========================*/

-- Create customer and account
EXEC create_customer_account(
    'Amit Kumar',
    '9876543210',
    'amit@gmail.com',
    'SAVINGS'
);

-- Deposit money
EXEC deposit_money(2001, 5000);

-- Withdraw money
EXEC withdraw_money(2001, 2000);

-- Balance inquiry
SELECT get_balance(2001) AS balance FROM dual;

-- Transaction history
SELECT * FROM transactions WHERE account_id = 2001;

