-- ================================================================
-- 강연회 키트 · DB 설치 (Supabase SQL Editor에 통째로 붙여 넣고 Run)
-- 1) 바로 아래 'CHANGE_ME'를 관리자 비밀번호로 바꾼 뒤 실행하세요.
-- 2) 여러 번 실행해도 안전합니다 (비밀번호를 바꿀 때도 다시 실행).
-- 테이블은 모두 ev_ 로 시작합니다.
-- ================================================================
create extension if not exists pgcrypto with schema extensions;

create table if not exists ev_admin (id int primary key default 1 check (id = 1), pw_hash text not null);
alter table ev_admin enable row level security;

do $$
declare pw text := 'CHANGE_ME';   -- ← 관리자 비밀번호 (8자 이상)
begin
  if pw = 'CHANGE_ME' or length(pw) < 8 then
    raise exception '맨 위 CHANGE_ME를 8자 이상 관리자 비밀번호로 바꾼 뒤 다시 실행하세요.';
  end if;
  insert into ev_admin (id, pw_hash) values (1, extensions.crypt(pw, extensions.gen_salt('bf')))
  on conflict (id) do update set pw_hash = excluded.pw_hash;
end $$;

-- ───────── 테이블 ─────────
create table if not exists ev_seasons (
  id uuid primary key default gen_random_uuid(), season_no int unique not null,
  name text, start_date date, end_date date,
  price int,            -- 기본 참가비 (원)
  capacity int, memo text, budget jsonb,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_schedule (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int not null,
  year int, month int, event_date date, time_text text, place text, host text,
  status text default '예정', public_note text, memo text,
  timetable jsonb not null default '[]'::jsonb, timetable_public boolean not null default false,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_speakers (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int,
  name text not null, role text, field text, status text default '후보', owner text,
  reason text, question text, contact text, memo text, photo_url text,
  is_public boolean default false, sort_order int default 0,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_applications (
  id uuid primary key default gen_random_uuid(), created_at timestamptz not null default now(),
  season_no int not null default 1, salon_no int default 1,
  name text not null, phone text not null, role text not null default '', inviter text not null default '',
  pass text not null default '', question text not null default '',
  status text not null default '접수',          -- 접수 / 확정 / 대기 / 취소
  memo text, paid_date date, refunded boolean not null default false,
  attend jsonb not null default '{}'::jsonb, after_party jsonb not null default '{}'::jsonb);

create table if not exists ev_members (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1,
  grp text not null default 'staff', name text not null default '', post text, role text, phone text, memo text,
  attend jsonb not null default '{}'::jsonb, after_party jsonb not null default '{}'::jsonb, sort int not null default 0,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_fees (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int,
  category text not null default '기타', speaker text,
  fee int, gift int,    -- 원
  status text default '지급 예정', paid_date date, memo text,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_meeting_notes (
  id uuid primary key default gen_random_uuid(), meeting_date date not null, title text not null,
  attendees text, content text, decisions text,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_actions (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1,
  owner text not null, action text not null, deadline date, status text default '진행 중',
  category text, support text, date_text text, sort_order int, memo text,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_decisions (
  id uuid primary key default gen_random_uuid(), decided_date date not null default current_date,
  category text not null, content text not null, memo text,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_plan_docs (
  id uuid primary key default gen_random_uuid(), title text not null, category text, content text, sort_order int default 0,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_milestones (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int default 1,
  period text, start_date date, end_date date, title text not null, owner text, criteria text,
  done boolean not null default false, sort_order int,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_messages (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int default 1,
  kind text not null, timing text, send_date date, body text, feedback text, approver text, executor text,
  status text default '작성 중', sent_date date, sort_order int,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_checklist (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int default 1,
  kind text not null, slot text, item text not null, owner text, result text,
  done boolean not null default false, sort_order int,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_surveys (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int,
  title text not null, intro text, deadline timestamptz, is_open boolean default true, ask_name boolean default false,
  questions jsonb default '[]'::jsonb, attach jsonb,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_survey_responses (
  id uuid primary key default gen_random_uuid(), survey_id uuid references ev_surveys(id) on delete cascade,
  name text, answers jsonb default '{}'::jsonb, picked jsonb default '{}'::jsonb, memo text,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_decks (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int not null default 1,
  kind text not null, data jsonb not null default '{}'::jsonb,
  created_at timestamptz default now(), updated_at timestamptz default now());

create table if not exists ev_files (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int not null default 1,
  kind text not null, name text, size int, b64 text not null, created_at timestamptz default now(),
  unique(season_no, salon_no, kind));

create table if not exists ev_share (
  token uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int not null,
  created_at timestamptz default now(), unique(season_no, salon_no));

create table if not exists ev_live (
  season_no int not null default 1, salon_no int not null, code text not null unique,
  open boolean not null default false, created_at timestamptz default now(), primary key (season_no, salon_no));

create table if not exists ev_live_q (
  id uuid primary key default gen_random_uuid(), season_no int not null default 1, salon_no int not null,
  body text not null, hidden boolean not null default false, created_at timestamptz default now());
create index if not exists ev_live_q_s on ev_live_q(season_no, salon_no, created_at);

create table if not exists ev_settings (key text primary key, value jsonb not null default '{}'::jsonb, updated_at timestamptz not null default now());

-- RLS 켜고 정책은 두지 않음: 브라우저는 테이블에 직접 접근 불가, 아래 함수로만 접근
do $$ declare t text; begin
  foreach t in array array['ev_seasons','ev_schedule','ev_speakers','ev_applications','ev_members','ev_fees','ev_meeting_notes',
    'ev_actions','ev_decisions','ev_plan_docs','ev_milestones','ev_messages','ev_checklist','ev_surveys','ev_survey_responses',
    'ev_decks','ev_files','ev_share','ev_live','ev_live_q','ev_settings'] loop
    execute format('alter table %I enable row level security', t);
  end loop; end $$;

-- ───────── 관리자 인증 + 공통 CRUD ─────────
create or replace function ev_auth(pw text) returns boolean
language sql security definer set search_path = public, extensions as $$
  select exists (select 1 from ev_admin where pw_hash = crypt(pw, pw_hash));
$$;

create or replace function ev_check_table(tbl text) returns void language plpgsql as $$
begin
  if tbl not in ('ev_meeting_notes','ev_speakers','ev_fees','ev_actions','ev_decisions','ev_plan_docs','ev_schedule','ev_surveys',
                 'ev_survey_responses','ev_seasons','ev_milestones','ev_messages','ev_checklist','ev_decks','ev_members') then
    raise exception 'invalid table';
  end if;
end $$;

create or replace function ev_list(pw text, tbl text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare res jsonb;
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  perform ev_check_table(tbl);
  execute format('select coalesce(jsonb_agg(to_jsonb(t) order by t.created_at desc), ''[]'') from %I t', tbl) into res;
  return res;
end $$;

create or replace function ev_save(pw text, tbl text, row_data jsonb) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare rid uuid; cols text; sets text; d jsonb;
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  perform ev_check_table(tbl);
  d := (row_data - 'created_at') || jsonb_build_object('updated_at', now());
  if d->>'id' is null then d := d || jsonb_build_object('id', gen_random_uuid(), 'created_at', now()); end if;
  select string_agg(format('%I', k), ','), string_agg(format('%I = excluded.%I', k, k), ',') filter (where k <> 'id')
    into cols, sets from jsonb_object_keys(d) k;
  execute format('insert into %I (%s) select %s from jsonb_populate_record(null::%I, $1) on conflict (id) do update set %s returning id',
    tbl, cols, cols, tbl, sets) using d into rid;
  return rid;
end $$;

create or replace function ev_delete(pw text, tbl text, rid uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  perform ev_check_table(tbl);
  execute format('delete from %I where id = $1', tbl) using rid;
end $$;

-- ───────── 사이트 설정 (히어로 배경, 신청 열림) ─────────
create or replace function ev_public_settings() returns jsonb
language sql security definer set search_path = public stable as $$
  select coalesce(jsonb_object_agg(key, value), '{}'::jsonb) from ev_settings;
$$;
create or replace function ev_set_setting(pw text, skey text, sval jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  insert into ev_settings(key,value,updated_at) values(skey,sval,now())
  on conflict(key) do update set value=excluded.value, updated_at=now();
end $$;
create or replace function ev_public_hero() returns text
language sql security definer set search_path = public stable as $$
  select b64 from ev_files where season_no=0 and salon_no=0 and kind='hero';
$$;

-- ───────── 홈페이지 공개 데이터 (내부 메모·담당자 제외) ─────────
create or replace function ev_public_speakers() returns table(name text, role text, field text, salon_no int, photo_url text)
language sql security definer set search_path = public as $$
  select name, role, field, salon_no, photo_url from ev_speakers where is_public order by salon_no nulls last, sort_order, created_at;
$$;

-- 시간표 공개: pub=false 줄 제외 + 괄호 안 사람 이름(한글 3자) 제거
create or replace function ev_clean_tt(tt jsonb) returns jsonb language sql immutable as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      't', x->>'t',
      'title', btrim(regexp_replace(coalesce(x->>'title',''), '\s*\([가-힣]{3}\)', '', 'g')),
      'note', btrim(regexp_replace(coalesce(x->>'note',''), '\s*\([가-힣]{3}\)', '', 'g'))) order by i), '[]'::jsonb)
  from jsonb_array_elements(coalesce(tt,'[]'::jsonb)) with ordinality e(x,i) where coalesce((x->>'pub')::boolean, true);
$$;

create or replace function ev_public_schedule() returns jsonb
language sql security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'season_no', season_no, 'salon_no', salon_no, 'year', year, 'month', month, 'event_date', event_date,
    'time_text', time_text, 'place', place, 'status', status, 'public_note', public_note,
    'timetable', case when timetable_public then ev_clean_tt(timetable) else null end
  ) order by season_no, salon_no), '[]') from ev_schedule;
$$;

-- ───────── 참가 신청 ─────────
-- via: 'late'(추가 신청 링크) 또는 특별 신청 링크 id → 신청 마감 중에도 접수
create or replace function ev_apply(name text, phone text, role text, inviter text, pass text, question text, via text default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare rid uuid;
begin
  if coalesce((select (value->>'open')::boolean from ev_settings where key='apply'),true)=false and coalesce(via,'')='' then
    raise exception '참가 신청이 마감되었습니다.';
  end if;
  if coalesce(trim(name),'')='' or coalesce(trim(phone),'')='' or coalesce(trim(role),'')=''
     or coalesce(trim(inviter),'')='' or coalesce(trim(pass),'')='' or length(trim(question))<10 then
    raise exception '필수 항목이 비어 있습니다.';
  end if;
  if length(question)>4000 or length(name)>100 or length(phone)>40 or length(role)>200 or length(inviter)>100 or length(pass)>100 or length(coalesce(via,''))>40 then
    raise exception '입력 길이를 초과했습니다.';
  end if;
  if exists (select 1 from ev_applications a where a.phone=ev_apply.phone and a.created_at>now()-interval '10 minutes') then
    raise exception '이미 접수된 신청입니다. 잠시 후 다시 시도해 주세요.';
  end if;
  insert into ev_applications(name,phone,role,inviter,pass,question,memo,season_no)
  values(trim(name),trim(phone),trim(role),trim(inviter),trim(pass),trim(question),
         case when via='late' then '추가 신청 링크로 접수' when coalesce(via,'')<>'' then via||' 링크로 접수' end,
         coalesce((select max(season_no) from ev_seasons),1)) returning id into rid;
  return rid;
end $$;

create or replace function ev_app_add(pw text, name text, phone text, role text default '', inviter text default '', pass text default '',
  question text default '', status text default '확정', memo text default null, season int default null) returns uuid
language plpgsql security definer set search_path = public as $$
declare rid uuid;
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  if coalesce(trim(name),'')='' or coalesce(trim(phone),'')='' then raise exception '이름과 연락처는 필수입니다.'; end if;
  insert into ev_applications(name,phone,role,inviter,pass,question,status,memo,season_no)
  values(trim(name),trim(phone),coalesce(trim(role),''),coalesce(trim(inviter),''),coalesce(trim(pass),''),coalesce(trim(question),''),
         coalesce(nullif(trim(status),''),'확정'),coalesce(nullif(trim(memo),''),'관리자 직접 등록'),
         coalesce(season,(select max(season_no) from ev_seasons),1)) returning id into rid;
  return rid;
end $$;

create or replace function ev_app_list(pw text) returns setof ev_applications
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  return query select * from ev_applications order by created_at desc;
end $$;

create or replace function ev_app_update(pw text, rid uuid, new_status text default null, new_memo text default null,
  new_paid_date text default null, new_refunded boolean default null, new_season int default null, new_after_party jsonb default null,
  new_attend jsonb default null, new_role text default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  update ev_applications set
    status = coalesce(new_status, status),
    memo = coalesce(new_memo, memo),
    paid_date = case when new_paid_date is not null then nullif(new_paid_date,'')::date
                     when new_status = '확정' and status <> '확정' and paid_date is null then (now() at time zone 'Asia/Seoul')::date
                     else paid_date end,
    refunded = coalesce(new_refunded, refunded),
    season_no = coalesce(new_season, season_no),
    after_party = coalesce(new_after_party, after_party),
    attend = coalesce(new_attend, attend),
    role = coalesce(nullif(trim(new_role),''), role)
  where id = rid;
end $$;

create or replace function ev_app_delete(pw text, rid uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  delete from ev_applications where id=rid;
end $$;

-- ───────── 설문 ─────────
create or replace function ev_public_survey(sid uuid) returns jsonb
language sql security definer set search_path = public as $$
  select jsonb_build_object('id', id, 'title', title, 'intro', intro, 'salon_no', salon_no,
    'deadline', deadline, 'is_open', is_open and (deadline is null or deadline > now()),
    'ask_name', ask_name, 'questions', questions, 'attach', attach)
  from ev_surveys where id = sid;
$$;

create or replace function ev_submit_survey(sid uuid, name text, answers jsonb) returns uuid
language plpgsql security definer set search_path = public as $$
declare rid uuid; s ev_surveys;
begin
  select * into s from ev_surveys where id = sid;
  if s.id is null then raise exception '설문을 찾을 수 없습니다.'; end if;
  if not s.is_open or (s.deadline is not null and s.deadline <= now()) then raise exception '마감된 설문입니다.'; end if;
  if answers is null or jsonb_typeof(answers) <> 'object' or length(answers::text) > 30000 then raise exception '응답 형식이 올바르지 않습니다.'; end if;
  if length(coalesce(name,'')) > 100 then raise exception '이름이 너무 깁니다.'; end if;
  insert into ev_survey_responses(survey_id, name, answers) values (sid, nullif(trim(name),''), answers) returning id into rid;
  return rid;
end $$;

-- ───────── 파일 (강연 PDF, 히어로 사진) ─────────
create or replace function ev_file_put(pw text, season int, salon int, fkind text, fname text, data text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  insert into ev_files(season_no,salon_no,kind,name,size,b64) values(season,salon,fkind,fname,(length(data)*3)/4,data)
  on conflict(season_no,salon_no,kind) do update set name=excluded.name,size=excluded.size,b64=excluded.b64,created_at=now();
end $$;
create or replace function ev_file_get(pw text, season int, salon int, fkind text) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  return (select jsonb_build_object('name',name,'b64',b64) from ev_files where season_no=season and salon_no=salon and kind=fkind);
end $$;
create or replace function ev_file_meta(pw text) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('season_no',season_no,'salon_no',salon_no,'kind',kind,'name',name,'size',size,'created_at',created_at)) from ev_files),'[]'::jsonb);
end $$;
create or replace function ev_file_delete(pw text, season int, salon int, fkind text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  delete from ev_files where season_no=season and salon_no=salon and kind=fkind;
end $$;

-- ───────── 진행 장표 공유 링크 ─────────
create or replace function ev_share_list(pw text) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  return coalesce((select jsonb_agg(to_jsonb(s)) from ev_share s),'[]'::jsonb);
end $$;
create or replace function ev_share_reset(pw text, season int, salon int) returns uuid
language plpgsql security definer set search_path = public as $$
declare t uuid := gen_random_uuid();
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  insert into ev_share(token,season_no,salon_no) values(t,season,salon)
  on conflict(season_no,salon_no) do update set token=excluded.token, created_at=now();
  return t;
end $$;
create or replace function ev_share_get(tok uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare s ev_share; sc ev_schedule; nx ev_schedule;
begin
  select * into s from ev_share where token=tok;
  if not found then raise exception '링크가 만료되었거나 올바르지 않습니다.'; end if;
  select * into sc from ev_schedule where season_no=s.season_no and salon_no=s.salon_no limit 1;
  select * into nx from ev_schedule where season_no=s.season_no and salon_no=s.salon_no+1 limit 1;
  return jsonb_build_object(
    'n', s.salon_no, 'season', s.season_no, 'date', sc.event_date, 'timetable', ev_clean_tt(sc.timetable),
    'speaker', (select jsonb_build_object('name',name,'role',role,'photo',photo_url) from ev_speakers
      where season_no=s.season_no and salon_no=s.salon_no order by (status='확정') desc limit 1),
    'next', case when nx.id is null then null else jsonb_build_object('n',s.salon_no+1,'date',nx.event_date) ||
      coalesce((select jsonb_build_object('name',name,'role',role,'photo',photo_url) from ev_speakers
        where season_no=s.season_no and salon_no=s.salon_no+1 order by (status='확정') desc limit 1),'{}'::jsonb) end,
    'decks', coalesce((select jsonb_object_agg(kind,data) from ev_decks where season_no=s.season_no and salon_no=s.salon_no),'{}'::jsonb),
    'pdf', exists(select 1 from ev_files where season_no=s.season_no and salon_no=s.salon_no and kind='talk'));
end $$;
create or replace function ev_share_pdf(tok uuid) returns text
language plpgsql security definer set search_path = public as $$
declare s ev_share;
begin
  select * into s from ev_share where token=tok;
  if not found then raise exception '링크가 만료되었거나 올바르지 않습니다.'; end if;
  return (select b64 from ev_files where season_no=s.season_no and salon_no=s.salon_no and kind='talk');
end $$;

-- ───────── 현장 질문 (QR) ─────────
create or replace function ev_live_qs(s int, n int, all_ boolean) returns jsonb
language sql security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('id',id,'body',body,'hidden',hidden,'at',created_at) order by created_at desc),'[]'::jsonb)
  from ev_live_q where season_no=s and salon_no=n and (all_ or not hidden);
$$;
create or replace function ev_live_admin(pw text, season int, salon int) returns jsonb
language plpgsql security definer set search_path = public as $$
declare l ev_live;
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  select * into l from ev_live where season_no=season and salon_no=salon;
  if not found then
    insert into ev_live(season_no,salon_no,code) values(season,salon,substr(md5(gen_random_uuid()::text),1,8)) returning * into l;
  end if;
  return jsonb_build_object('code',l.code,'open',l.open,'qs',ev_live_qs(season,salon,true));
end $$;
create or replace function ev_live_set(pw text, season int, salon int, is_open boolean, new_code boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  perform ev_live_admin(pw,season,salon);
  update ev_live set open=is_open, code=case when new_code then substr(md5(gen_random_uuid()::text),1,8) else code end
  where season_no=season and salon_no=salon;
  return ev_live_admin(pw,season,salon);
end $$;
create or replace function ev_live_mod(pw text, qid uuid, hide boolean default null, del boolean default false) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not ev_auth(pw) then raise exception 'unauthorized'; end if;
  if del then delete from ev_live_q where id=qid; else update ev_live_q set hidden=coalesce(hide,hidden) where id=qid; end if;
end $$;
create or replace function ev_live_share(tok uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare s ev_share; l ev_live;
begin
  select * into s from ev_share where token=tok;
  if not found then raise exception '링크가 만료되었거나 올바르지 않습니다.'; end if;
  select * into l from ev_live where season_no=s.season_no and salon_no=s.salon_no;
  return jsonb_build_object('code',l.code,'open',coalesce(l.open,false),'qs',ev_live_qs(s.season_no,s.salon_no,false));
end $$;
create or replace function ev_live_info(c text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare l ev_live; sp text; rl text;
begin
  select * into l from ev_live where code=c;
  if not found then raise exception '올바르지 않은 주소입니다.'; end if;
  select name, role into sp, rl from ev_speakers where season_no=l.season_no and salon_no=l.salon_no order by (status='확정') desc limit 1;
  return jsonb_build_object('season',l.season_no,'n',l.salon_no,'open',l.open,'speaker',sp,'role',rl);
end $$;
create or replace function ev_live_ask(c text, q text) returns void
language plpgsql security definer set search_path = public as $$
declare l ev_live; t text := btrim(coalesce(q,''));
begin
  select * into l from ev_live where code=c;
  if not found then raise exception '올바르지 않은 주소입니다.'; end if;
  if not l.open then raise exception '지금은 질문을 받고 있지 않습니다.'; end if;
  if char_length(t) < 2 then raise exception '질문을 적어 주세요.'; end if;
  if char_length(t) > 300 then raise exception '300자 이내로 적어 주세요.'; end if;
  if (select count(*) from ev_live_q where season_no=l.season_no and salon_no=l.salon_no) >= 300 then raise exception '질문이 너무 많아 더 받을 수 없습니다.'; end if;
  insert into ev_live_q(season_no,salon_no,body) values(l.season_no,l.salon_no,t);
end $$;

-- ───────── 실행 권한: 브라우저(anon)는 아래 함수만 호출 가능 ─────────
do $$ declare f text; begin
  for f in select p.oid::regprocedure::text from pg_proc p join pg_namespace n on n.oid=p.pronamespace
           where n.nspname='public' and p.proname like 'ev\_%' loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
  end loop;
  for f in select p.oid::regprocedure::text from pg_proc p join pg_namespace n on n.oid=p.pronamespace
           where n.nspname='public' and p.proname in ('ev_auth','ev_list','ev_save','ev_delete','ev_public_settings','ev_set_setting','ev_public_hero',
             'ev_public_speakers','ev_public_schedule','ev_apply','ev_app_add','ev_app_list','ev_app_update','ev_app_delete',
             'ev_public_survey','ev_submit_survey','ev_file_put','ev_file_get','ev_file_meta','ev_file_delete',
             'ev_share_list','ev_share_reset','ev_share_get','ev_share_pdf',
             'ev_live_admin','ev_live_set','ev_live_mod','ev_live_share','ev_live_info','ev_live_ask') loop
    execute format('grant execute on function %s to anon, authenticated', f);
  end loop;
end $$;

-- ───────── 처음 한 번만 채우는 기본값 ─────────
insert into ev_seasons (season_no, name) values (1, 'Season 1') on conflict (season_no) do nothing;
insert into ev_settings(key,value) values('apply','{"open":true}'::jsonb) on conflict(key) do nothing;
insert into ev_schedule (season_no, salon_no, status, public_note)
select 1, n, '예정', '세부 일정 추후 공지' from generate_series(1,4) n where not exists (select 1 from ev_schedule);

select '설치 완료' as result;
