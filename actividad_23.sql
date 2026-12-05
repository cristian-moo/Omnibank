CREATE OR REPLACE FUNCTION core.fn_signed_amount(
    p_type core.tipo_transaccion,
    p_amount numeric
)
RETURNS numeric
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_amount < 0 THEN
        RAISE EXCEPTION 'El importe debe ser positivo';
    END IF;

    CASE p_type
        WHEN 'DEPOSIT' THEN
            RETURN p_amount;
        WHEN 'WITHDRAWAL' THEN
            RETURN -p_amount;
        WHEN 'TRANSFER' THEN
            RETURN -p_amount;
        ELSE
            RAISE EXCEPTION 'Tipo de transaccion no soportado: %', p_type;
    END CASE;
END;
$$;

SELECT
    core.fn_signed_amount('DEPOSIT', 25) AS deposito,
    core.fn_signed_amount('WITHDRAWAL', 5) AS retiro;

CREATE OR REPLACE PROCEDURE core.prc_record_deposit(
    p_account_id uuid,
    p_amount numeric
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_balance numeric;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe del deposito debe ser positivo';
    END IF;

    IF p_account_id IS NULL THEN
        RAISE EXCEPTION 'El ID de cuenta es obligatorio';
    END IF;

    SELECT balance
    INTO v_balance
    FROM core.accounts
    WHERE account_id = p_account_id
      AND status = 'ACTIVE'
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La cuenta % no existe o no esta activa', p_account_id;
    END IF;

    UPDATE core.accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO core.transactions (
        account_id,
        tx_type,
        amount
    )
    VALUES (
        p_account_id,
        'DEPOSIT',
        core.fn_signed_amount('DEPOSIT', p_amount)
    );
END;
$$;

fix:
CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_type core.tipo_transaccion,p_amount numeric)
RETURNS numeric LANGUAGE sql IMMUTABLE STRICT AS $$
 SELECT CASE WHEN p_type='DEPOSIT' THEN p_amount ELSE -p_amount END;
$$;
CREATE OR REPLACE PROCEDURE core.prc_record_deposit(p_account_id uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'amount must be positive'; END IF;
 UPDATE core.accounts SET balance=balance+p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active;
 IF NOT FOUND THEN RAISE EXCEPTION 'active account not found'; END IF;
 INSERT INTO core.transactions(account_id,tx_type,amount,description)
 VALUES(p_account_id,'DEPOSIT',p_amount,'Depósito registrado por procedimiento');
END; $$;
SELECT core.fn_signed_amount('DEPOSIT'::core.tipo_transaccion,25) AS deposit_flow,
       core.fn_signed_amount('WITHDRAWAL'::core.tipo_transaccion,25) AS withdrawal_flow;
SELECT balance AS before_balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS before_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
BEGIN;
CALL core.prc_record_deposit('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance AS trial_balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS trial_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;
SELECT balance AS after_rollback FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS events_after_rollback FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

lo que aprendi:
Aprendí a crear una función inmutable y estricta (IMMUTABLE, STRICT) con CASE y RAISE EXCEPTION para calcular montos con signo según el tipo de movimiento, y un procedimiento (CREATE OR REPLACE PROCEDURE) con bloqueo pesimista (FOR UPDATE), validaciones y actualización de saldo e inserción en transacciones.