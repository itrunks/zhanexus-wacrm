-- Run only against the disposable evaluation database after every migration.
-- psql -v ON_ERROR_STOP=1 -f ... ; all fixture mutations roll back.
BEGIN;
-- db start is database-only: it does not configure hosted API table grants.
-- Provision just this probe's API permissions transactionally; RLS remains on.
-- This probe therefore validates RLS, not full application permission setup.
GRANT SELECT ON public.profiles, public.accounts TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.contacts TO authenticated;
INSERT INTO auth.users (id, email, raw_user_meta_data) VALUES
 ('11111111-1111-4111-8111-111111111111', 'tenant-a@evaluation.invalid', '{"full_name":"Synthetic A"}'),
 ('22222222-2222-4222-8222-222222222222', 'tenant-b@evaluation.invalid', '{"full_name":"Synthetic B"}');
DO $$ BEGIN
 IF (SELECT count(DISTINCT account_id) FROM public.profiles WHERE user_id IN
 ('11111111-1111-4111-8111-111111111111','22222222-2222-4222-8222-222222222222')) <> 2 THEN
  RAISE EXCEPTION 'Synthetic users must bootstrap into different accounts';
 END IF;
END $$;
INSERT INTO public.contacts (id,user_id,account_id,phone,name)
 SELECT 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',user_id,account_id,'+15550000001','Synthetic contact A'
 FROM public.profiles WHERE user_id='11111111-1111-4111-8111-111111111111';
INSERT INTO public.contacts (id,user_id,account_id,phone,name)
 SELECT 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',user_id,account_id,'+15550000002','Synthetic contact B'
 FROM public.profiles WHERE user_id='22222222-2222-4222-8222-222222222222';
SELECT set_config('evaluation.b_account',account_id::text,true) FROM public.profiles WHERE user_id='22222222-2222-4222-8222-222222222222';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',true);
DO $$ DECLARE n integer; BEGIN
 IF (SELECT count(*) FROM contacts WHERE id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa') <> 1 THEN
  RAISE EXCEPTION 'Own contact not readable'; END IF;
 IF EXISTS (SELECT 1 FROM contacts WHERE id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb') THEN
  RAISE EXCEPTION 'Cross-account read allowed'; END IF;
 UPDATE contacts SET name='Attack' WHERE id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
 GET DIAGNOSTICS n=ROW_COUNT;
 IF n<>0 THEN RAISE EXCEPTION 'Cross-account update allowed'; END IF;
 DELETE FROM contacts WHERE id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
 GET DIAGNOSTICS n=ROW_COUNT;
 IF n<>0 THEN RAISE EXCEPTION 'Cross-account delete allowed'; END IF;
 BEGIN
  INSERT INTO contacts (user_id,account_id,phone,name) VALUES ('11111111-1111-4111-8111-111111111111',current_setting('evaluation.b_account')::uuid,'+15550000003','Cross-account injection');
  RAISE EXCEPTION 'Cross-account insert allowed';
 EXCEPTION WHEN insufficient_privilege THEN NULL;
 END;
 BEGIN
  PERFORM public.set_member_role('22222222-2222-4222-8222-222222222222','agent');
  RAISE EXCEPTION 'Cross-account membership RPC allowed';
 EXCEPTION WHEN insufficient_privilege THEN NULL;
 END;
END $$;
SELECT set_config('request.jwt.claim.sub','22222222-2222-4222-8222-222222222222',true);
DO $$ BEGIN
 IF (SELECT count(*) FROM contacts WHERE id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' AND name='Synthetic contact B')<>1 THEN
  RAISE EXCEPTION 'Tenant B data changed or unreadable'; END IF;
 IF EXISTS (SELECT 1 FROM contacts WHERE id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa') THEN
  RAISE EXCEPTION 'Reverse cross-account read allowed'; END IF;
END $$;
RESET ROLE;
ROLLBACK;
