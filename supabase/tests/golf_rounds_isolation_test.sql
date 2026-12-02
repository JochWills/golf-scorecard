-- Proves each user can only see and change their own golf rounds.
-- Safe to run: it always ends with an error on purpose, so everything it did
-- (two throwaway test users and one test round) is rolled back.
-- Expected output: an ERROR whose message lists the results. Every line should say 0 rows or blocked,
-- except "A inserts + sees own round" and "A's round still intact", which should be 1.
do $$
declare a uuid:=gen_random_uuid(); b uuid:=gen_random_uuid(); n int; o text:='';
begin
  insert into auth.users(id,email,aud,role) values
    (a,'golf-iso-a@example.invalid','authenticated','authenticated'),
    (b,'golf-iso-b@example.invalid','authenticated','authenticated');

  -- user A
  perform set_config('role','authenticated',true);
  perform set_config('request.jwt.claims',json_build_object('sub',a,'role','authenticated')::text,true);
  insert into public.golf_rounds(id,data) values('isotest01','{"course":"A course"}');
  select count(*) into n from public.golf_rounds where id='isotest01' and user_id=a; o:=o||E'\nA inserts + sees own round: '||n;
  begin insert into public.golf_rounds(id,user_id,data) values('isotest02',b,'{}'); o:=o||E'\nA insert as B: ALLOWED (BAD)';
  exception when others then o:=o||E'\nA insert with user_id=B: blocked'; end;

  -- user B
  perform set_config('request.jwt.claims',json_build_object('sub',b,'role','authenticated')::text,true);
  select count(*) into n from public.golf_rounds; o:=o||E'\nB select: '||n||' rows';
  update public.golf_rounds set data='{"course":"hacked"}' where id='isotest01'; get diagnostics n=row_count; o:=o||E'\nB update A''s round: '||n||' rows';
  delete from public.golf_rounds where id='isotest01'; get diagnostics n=row_count; o:=o||E'\nB delete A''s round: '||n||' rows';
  begin insert into public.golf_rounds(id,user_id,data) values('isotest01',b,'{}') on conflict(id) do update set data=excluded.data, user_id=excluded.user_id;
    o:=o||E'\nB upsert over A''s round: ALLOWED (BAD)';
  exception when others then o:=o||E'\nB upsert over A''s round: blocked'; end;

  -- back to A
  perform set_config('request.jwt.claims',json_build_object('sub',a,'role','authenticated')::text,true);
  begin update public.golf_rounds set user_id=b where id='isotest01'; o:=o||E'\nA hand round to B: ALLOWED (BAD)';
  exception when others then o:=o||E'\nA hand round to B: blocked'; end;
  select count(*) into n from public.golf_rounds where id='isotest01' and data->>'course'='A course' and user_id=a; o:=o||E'\nA''s round still intact: '||n;

  -- anon (not signed in)
  perform set_config('role','anon',true);
  perform set_config('request.jwt.claims',json_build_object('role','anon')::text,true);
  begin select count(*) into n from public.golf_rounds; o:=o||E'\nanon select: '||n||' rows';
  exception when others then o:=o||E'\nanon select: blocked'; end;
  begin insert into public.golf_rounds(id,user_id,data) values('isotest03',a,'{}'); o:=o||E'\nanon insert: ALLOWED (BAD)';
  exception when others then o:=o||E'\nanon insert: blocked'; end;

  raise exception 'ISOLATION TEST (rolled back):%', o;
end $$;
