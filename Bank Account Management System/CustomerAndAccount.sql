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

