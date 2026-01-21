-- DigitalBank - Audit triggers (PostgreSQL)

-- Generic audit function for UPDATE/DELETE/INSERT
CREATE OR REPLACE FUNCTION audit_row_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  rec_id BIGINT;
BEGIN
  -- Try to capture an id-like field
  rec_id := NULL;

  -- If the table has a primary key named *_id, store it when possible
  -- We'll attempt common names; if not found, record_id stays NULL
  IF TG_OP IN ('UPDATE','INSERT') THEN
    BEGIN
      rec_id := (to_jsonb(NEW)->>'id')::bigint;
    EXCEPTION WHEN others THEN
      rec_id := NULL;
    END;
  ELSE
    BEGIN
      rec_id := (to_jsonb(OLD)->>'id')::bigint;
    EXCEPTION WHEN others THEN
      rec_id := NULL;
    END;
  END IF;

  INSERT INTO audit_logs (user_id, action, table_name, record_id, metadata)
  VALUES (
    auth.uid(),
    TG_OP,
    TG_TABLE_NAME,
    rec_id,
    jsonb_build_object(
      'old', CASE WHEN TG_OP IN ('UPDATE','DELETE') THEN to_jsonb(OLD) ELSE NULL END,
      'new', CASE WHEN TG_OP IN ('UPDATE','INSERT') THEN to_jsonb(NEW) ELSE NULL END
    )
  );

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  ELSE
    RETURN NEW;
  END IF;
END;
$$;

-- Accounts: audit UPDATE + DELETE (as requested)
DROP TRIGGER IF EXISTS trg_audit_accounts_update ON accounts;
DROP TRIGGER IF EXISTS trg_audit_accounts_delete ON accounts;

CREATE TRIGGER trg_audit_accounts_update
AFTER UPDATE ON accounts
FOR EACH ROW
EXECUTE FUNCTION audit_row_change();

CREATE TRIGGER trg_audit_accounts_delete
AFTER DELETE ON accounts
FOR EACH ROW
EXECUTE FUNCTION audit_row_change();

-- Cards: audit UPDATE (status changes by customer_service/admin)
DROP TRIGGER IF EXISTS trg_audit_cards_update ON cards;

CREATE TRIGGER trg_audit_cards_update
AFTER UPDATE ON cards
FOR EACH ROW
EXECUTE FUNCTION audit_row_change();
