CREATE OR REPLACE TRIGGER trg_transaction_log
AFTER UPDATE OF balance ON accounts
FOR EACH ROW
BEGIN
    DBMS_OUTPUT.PUT_LINE('Balance updated for Account ID: ' || :NEW.account_id);
END;
