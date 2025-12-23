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
        'Money Deposited'
    );

    COMMIT;
END;
