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
        'Money Withdrawn'
    );

    COMMIT;

EXCEPTION
    WHEN insufficient_balance THEN
        DBMS_OUTPUT.PUT_LINE('Error: Insufficient balance');
END;
