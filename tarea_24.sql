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

fix:
CREATE OR REPLACE FUNCTION core.fn_guard_transaction_mutation() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION 'transaction history is append only';
END; $$;
CREATE TRIGGER trg_guard_transaction_mutation
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW EXECUTE FUNCTION core.fn_guard_transaction_mutation();

-- Prueba aislada del comportamiento esperado.
DO $$
BEGIN
 BEGIN
  UPDATE core.transactions SET amount=amount+1
  WHERE transaction_id='10000000-0000-0000-0000-000000000001';
  RAISE EXCEPTION 'UPDATE unexpectedly succeeded';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM <> 'transaction history is append only' THEN RAISE; END IF;
 END;
 BEGIN
  DELETE FROM core.transactions
  WHERE transaction_id='10000000-0000-0000-0000-000000000001';
  RAISE EXCEPTION 'DELETE unexpectedly succeeded';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM <> 'transaction history is append only' THEN RAISE; END IF;
 END;
 ASSERT (SELECT amount=150 FROM core.transactions
         WHERE transaction_id='10000000-0000-0000-0000-000000000001'), 'history changed';
END $$;
SELECT transaction_id,account_id,tx_type,amount
FROM core.transactions
WHERE transaction_id='10000000-0000-0000-0000-000000000001';
SELECT event_id,event_type,recorded_at,payload
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' ORDER BY event_id;

lo que aprendi: Aprendí a bloquear cualquier UPDATE o DELETE sobre el historial de transacciones mediante un disparador BEFORE, capturar los errores con EXCEPTION WHEN OTHERS y SQLERRM, y extraer campos específicos (old_balance y new_balance) desde el registro de auditoría JSONB.


