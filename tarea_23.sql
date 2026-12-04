CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(
    p_account_id uuid,
    p_amount numeric
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe del retiro debe ser positivo';
    END IF;

    UPDATE core.accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id
      AND status = 'ACTIVE'
      AND balance >= p_amount;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cuenta inexistente, inactiva o fondos insuficientes';
    END IF;

    INSERT INTO core.transactions (
        account_id,
        tx_type,
        amount
    )
    VALUES (
        p_account_id,
        'WITHDRAWAL'::core.tipo_transaccion,
        p_amount
    );
END;
$$;

SELECT account_id, account_number, balance
FROM core.transactions
WHERE account_id = (
    SELECT account_id
    FROM core.accounts
    WHERE account_number = 'ACCT-1001'
);

DO $$
DECLARE
    v_account_id uuid;
BEGIN
    SELECT account_id
    INTO v_account_id
    FROM core.accounts
    WHERE account_number = 'ACCT-1001';

    BEGIN
        CALL core.prc_record_withdrawal(
            v_account_id,
            100000
        );
    END;
END;
$$;
