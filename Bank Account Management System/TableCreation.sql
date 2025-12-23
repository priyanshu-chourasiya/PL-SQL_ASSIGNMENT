-- CUSTOMERS TABLE
CREATE TABLE customers (
    customer_id NUMBER PRIMARY KEY,
    full_name   VARCHAR2(100) NOT NULL,
    phone       VARCHAR2(15) UNIQUE,
    email       VARCHAR2(100) UNIQUE,
    created_at  DATE DEFAULT SYSDATE
);

-- ACCOUNTS TABLE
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

-- TRANSACTIONS TABLE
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
