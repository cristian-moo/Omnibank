CREATE OR REPLACE FUNCTION audit.prevent_transaction_modification()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'Historial INMUTABLE: no se permite actualizar ni eliminar movimientos historicos';
END;
$$;

DROP TRIGGER IF EXISTS trg_transaction_immutable
ON core.transactions;

CREATE TRIGGER trg_transaction_immutable
BEFORE UPDATE OR DELETE
ON core.transactions
FOR EACH ROW
EXECUTE FUNCTION audit.prevent_transaction_modification();

SELECT
    transaction_id,
    amount,
    transaction_type,
    account_id
FROM core.transactions
WHERE transaction_id =
    '10000000-0000-0000-0000-000000000001';

DO $$
BEGIN
    BEGIN
        UPDATE core.transactions
        SET amount = 200
        WHERE transaction_id =
            '10000000-0000-0000-0000-000000000001';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'ERROR UPDATE %', SQLERRM;
    END;
END;
$$;

SELECT
    transaction_id,
    amount,
    transaction_type,
    account_id
FROM core.transactions
WHERE transaction_id =
    '10000000-0000-0000-0000-000000000001';

DO $$
BEGIN
    BEGIN
        DELETE FROM core.transactions
        WHERE transaction_id =
            '10000000-0000-0000-0000-000000000001';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'ERROR DELETE %', SQLERRM;
    END;
END;
$$;

SELECT
    transaction_id,
    amount,
    transaction_type,
    account_id
FROM core.transactions
WHERE transaction_id =
    '10000000-0000-0000-0000-000000000001';

SELECT
    event_id,
    source_table,
    event_type,
    record_id,
    payload,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';

SELECT
    payload->>'old_balance' AS old_balance,
    payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';
