-- Схема для следующего этапа (Supabase / PostgreSQL)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  grade smallint check (grade between 9 and 11),
  created_at timestamptz default now()
);
create table public.subjects (
  id text primary key,
  title text not null
);
create table public.questions (
  id bigint generated always as identity primary key,
  subject_id text references public.subjects(id),
  grade smallint not null check (grade between 9 and 11),
  prompt text not null,
  options jsonb not null,
  correct_option smallint not null check (correct_option between 0 and 3),
  explanation text,
  approved boolean default false
);
create table public.attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  subject_id text references public.subjects(id),
  grade smallint not null check (grade between 9 and 11),
  correct_count smallint not null,
  total_count smallint not null default 40,
  duration_seconds integer not null,
  completed_at timestamptz default now()
);
create table public.diplomas (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid unique references public.attempts(id) on delete cascade,
  certificate_code text unique not null,
  issued_at timestamptz default now()
);
-- Включить RLS и написать политики до публикации. Правильные ответы нельзя
-- открывать анонимным клиентам: проверку нужно выполнять на серверной стороне.
