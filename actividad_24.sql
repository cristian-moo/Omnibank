CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
    event_id BIGSERIAL PRIMARY KEY,
    source_table TEXT NOT NULL,
    event_type TEXT NOT NULL,
    record_id UUID NOT NULL,
    payload JSONB NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION audit.log_balance_update()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.balance IS DISTINCT FROM NEW.balance THEN
        INSERT INTO audit.universal_cdc_ledger (
            source_table,
            event_type,
            record_id,
            payload
        )
        VALUES (
            'core.accounts',
            'BALANCE_UPDATED',
            NEW.account_id,
            jsonb_build_object(
                'old_balance', OLD.balance,
                'new_balance', NEW.balance
            )
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_account_balance_cdc
ON core.accounts;

CREATE TRIGGER trg_account_balance_cdc
AFTER UPDATE OF balance
ON core.accounts
FOR EACH ROW
WHEN (OLD.balance IS DISTINCT FROM NEW.balance)
EXECUTE FUNCTION audit.log_balance_update();

SELECT
    account_id,
    account_number,
    balance
FROM core.accounts
WHERE account_number = 'ACCT-3001';
