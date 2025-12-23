-- Create customer & account
EXEC create_customer_account('Rahul Sharma','9876543210','rahul@gmail.com','SAVINGS');

-- Deposit money
EXEC deposit_money(2001, 5000);

-- Withdraw money
EXEC withdraw_money(2001, 2000);

-- Check balance
SELECT get_balance(2001) FROM dual;

-- View transaction history
SELECT * FROM transactions WHERE account_id = 2001;
