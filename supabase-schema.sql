-- ============================================================
--  🏢 굉장한미인비서실 · Supabase 스키마
--  Supabase Dashboard → SQL Editor 에 이 파일 내용을 그대로 붙여 넣고 RUN 하세요.
--  한 번만 실행하면 됩니다. (여러 번 실행해도 안전하게 작성됨)
-- ============================================================

-- 0) 확장
create extension if not exists pgcrypto;

-- 1) 피클 상태 테이블 (한 줄 = 한 피클)
create table if not exists public.pickle_states (
  id          text primary key,          -- heedeung / hiroshi / boseul
  name        text,                      -- 표시 이름
  owner       text,                      -- 사람 이름
  zone        text not null default 'office',   -- office | meeting | cafe | lounge
  status      text default '업무 중',     -- 말풍선 상태 메시지
  x           double precision,          -- 사무실 좌표
  y           double precision,
  updated_at  timestamptz not null default now()
);

-- 2) 채팅 테이블
create table if not exists public.office_messages (
  id          uuid primary key default gen_random_uuid(),
  sender_id   text not null,             -- 보낸 피클 id
  sender_name text not null,
  body        text not null check (char_length(body) <= 500),
  created_at  timestamptz not null default now()
);

create index if not exists office_messages_created_idx
  on public.office_messages (created_at desc);

-- 3) RLS 켜고 "공개 읽기/쓰기" 정책 (anon key 로 접속하는 사무실 앱)
alter table public.pickle_states   enable row level security;
alter table public.office_messages enable row level security;

drop policy if exists "pickle_states public read"   on public.pickle_states;
drop policy if exists "pickle_states public write"  on public.pickle_states;
drop policy if exists "office_messages public read" on public.office_messages;
drop policy if exists "office_messages public write" on public.office_messages;

create policy "pickle_states public read"
  on public.pickle_states for select
  to anon, authenticated using (true);

create policy "pickle_states public write"
  on public.pickle_states for all
  to anon, authenticated using (true) with check (true);

create policy "office_messages public read"
  on public.office_messages for select
  to anon, authenticated using (true);

create policy "office_messages public write"
  on public.office_messages for insert
  to anon, authenticated with check (true);

-- 4) 권한
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.pickle_states   to anon, authenticated;
grant select, insert, delete         on public.office_messages to anon, authenticated;

-- 5) Realtime publication 활성화 (이미 들어가 있으면 조용히 넘어감)
do $$
begin
  begin
    alter publication supabase_realtime add table public.pickle_states;
  exception when duplicate_object then null;
            when others then raise notice 'pickle_states publication: %', sqlerrm;
  end;
  begin
    alter publication supabase_realtime add table public.office_messages;
  exception when duplicate_object then null;
            when others then raise notice 'office_messages publication: %', sqlerrm;
  end;
end $$;

-- 6) 세 피클 자리 미리 만들어 두기
insert into public.pickle_states (id, name, owner, zone, status, x, y)
values
  ('heedeung', '오대수',        '유림',  'office', '업무 중', 70, 25.5),
  ('hiroshi',  '히로시',        '심찬미', 'office', '집중 중', 92, 25.5),
  ('boseul',   '포로리',        '이보슬', 'office', '업무 중', 114, 25.5)
on conflict (id) do nothing;

-- 끝! 이제 페이지의 ⚙️ 실시간 DB 설정에 URL 과 anon key 를 넣으면 실시간 연결됩니다.
