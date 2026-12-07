
create schema if not exists quiz_private;
revoke all on schema quiz_private from public, anon, authenticated;
grant usage on schema quiz_private to service_role;
create table quiz_private.packs (id text primary key, questions jsonb not null check(jsonb_typeof(questions)='array'));
create table quiz_private.rooms (code text primary key, host text not null, mode text not null, seconds int not null, phase text not null default 'lobby', idx int not null default 0, deadline timestamptz, players jsonb not null default '{}', answers jsonb not null default '{}', awards jsonb not null default '{}', questions jsonb not null, created_at timestamptz not null default now());
alter table quiz_private.packs enable row level security;
alter table quiz_private.rooms enable row level security;
revoke all on all tables in schema quiz_private from public, anon, authenticated;
grant select on quiz_private.packs to service_role;
grant select, insert, update, delete on quiz_private.rooms to service_role;
insert into quiz_private.packs values ('demo-v1', $pack$[{"round":"General knowledge","type":"choice","prompt":"Which country gifted the Statue of Liberty to the United States?","options":["Germany","France","Italy","Spain"],"answer":"France","fact":"France gifted the statue to the United States."},{"round":"General knowledge","type":"text","prompt":"What is the largest planet in our solar system?","answer":"Jupiter","aliases":["jupiter"],"fact":"Jupiter is the largest planet."},{"round":"General knowledge","type":"choice","prompt":"Which board game features a character called Colonel Mustard?","options":["Monopoly","Cluedo","Scrabble","Risk"],"answer":"Cluedo","fact":"Cluedo is known as Clue in North America."},{"round":"Christmas","type":"choice","prompt":"In The Twelve Days of Christmas, what is given on the fifth day?","options":["Five gold rings","Five calling birds","Five French hens","Five turtle doves"],"answer":"Five gold rings","fact":"The fifth gift is five gold rings."},{"round":"Christmas","type":"text","prompt":"Which plant is traditionally hung up for a Christmas kiss?","answer":"Mistletoe","fact":"Mistletoe is a traditional Christmas decoration."},{"round":"Christmas","type":"choice","prompt":"Which reindeer has a name meaning thunder in German?","options":["Dasher","Donner","Comet","Vixen"],"answer":"Donner","fact":"Donner means thunder in German."},{"round":"Film and television","type":"text","prompt":"What is the surname of Kevin, the boy left behind in Home Alone?","answer":"McCallister","aliases":["kevin mccallister","mccalister","macallister"],"fact":"Kevin McCallister is played by Macaulay Culkin."},{"round":"Film and television","type":"choice","prompt":"In the film Elf, which city does Buddy travel to in search of his father?","options":["Chicago","Boston","New York City","Seattle"],"answer":"New York City","fact":"Buddy travels to New York City."},{"round":"Film and television","type":"choice","prompt":"Which animated film features a snowman named Olaf?","options":["Tangled","Frozen","Moana","Encanto"],"answer":"Frozen","fact":"Olaf is the snowman in Frozen."},{"round":"Higher or lower","type":"choice","prompt":"Does an adult human typically have more or fewer bones than the number of days in a non-leap year?","options":["More","Fewer"],"answer":"Fewer","fact":"206 bones versus 365 days."},{"round":"Higher or lower","type":"choice","prompt":"Is the number of squares on a standard chessboard higher or lower than the number of keys on a standard piano?","options":["Higher","Lower"],"answer":"Lower","fact":"A chessboard has 64 squares; a standard piano has 88 keys."},{"round":"Higher or lower","type":"choice","prompt":"Is the number of letters in the English alphabet higher or lower than the number of chemical elements in the periodic table?","options":["Higher","Lower"],"answer":"Lower","fact":"26 letters versus 118 named elements."},{"round":"Closest wins","type":"number","prompt":"How many minutes are there in a non-leap year?","answer":525600,"fact":"365 × 24 × 60 = 525,600."},{"round":"Closest wins","type":"number","prompt":"In what year did the first Toy Story film have its original cinema release?","answer":1995,"fact":"Toy Story was first released in 1995."},{"round":"Closest wins","type":"number","prompt":"How many dots are there on all six faces of a standard six-sided die?","answer":21,"fact":"1 + 2 + 3 + 4 + 5 + 6 = 21."}]$pack$::jsonb);
create function quiz_private.normalise(s text) returns text language sql immutable set search_path='' as $$ select regexp_replace(lower(coalesce(s,'')), '[^[:alnum:]]', '', 'g') $$;
create function public.christmas_quiz_action(p_action text,p_data jsonb) returns jsonb language plpgsql security invoker set search_path='' as $fn$
declare
 r quiz_private.rooms%rowtype; code text; t text; name text; a text; q jsonb; k text; v jsonb; best numeric; delta numeric; award int; tm timestamptz; outj jsonb; num int; tries int; n int; mode_in text; secs int;
begin
 if p_action not in ('create','join','state','start','continue','answer') or jsonb_typeof(p_data) is distinct from 'object' then raise exception 'Invalid action'; end if;
 tm:=clock_timestamp();
 if p_action='create' then
   mode_in:=coalesce(p_data->>'mode','individual'); secs:=coalesce((p_data->>'seconds')::int,30);
   if mode_in not in ('individual','team') or secs not in (20,30,45,60) then raise exception 'Invalid settings'; end if;
   -- Bound room creation and lifetime. Anonymous room creation is intentionally public through the gateway.
   perform pg_advisory_xact_lock(912251226);
   delete from quiz_private.rooms where created_at < tm-interval '24 hours';
   if (select count(*) from quiz_private.rooms where created_at > tm-interval '1 hour')>=30 then raise exception 'Room creation limit reached'; end if;
   t:=replace(gen_random_uuid()::text,'-','')||replace(gen_random_uuid()::text,'-','');
   for tries in 1..20 loop
      code:=(100000+floor(random()*900000))::int::text;
      insert into quiz_private.rooms(code,host,mode,seconds,questions) select code,t,mode_in,secs,questions from quiz_private.packs where id='demo-v1' on conflict do nothing;
      if found then return jsonb_build_object('code',code,'token',t); end if;
   end loop;
   raise exception 'Could not create room';
 end if;
 code:=p_data->>'code'; t:=coalesce(p_data->>'token','');
 select * into r from quiz_private.rooms x where x.code=christmas_quiz_action.code and x.created_at>tm-interval '24 hours' for update;
 if not found then raise exception 'Room or session not found'; end if;
 tm:=clock_timestamp();
 if p_action='join' then
   name:=btrim(coalesce(p_data->>'name',''));
   if r.phase<>'lobby' then raise exception 'Game already started'; end if;
   if length(name)<1 or length(name)>30 then raise exception 'Enter a name up to 30 characters'; end if;
   if (select count(*) from jsonb_each(r.players))>=12 then raise exception 'Room is full'; end if;
   if exists(select 1 from jsonb_each(r.players) e where lower(e.value->>'name')=lower(name)) then raise exception 'Name already in use'; end if;
   t:=replace(gen_random_uuid()::text,'-','')||replace(gen_random_uuid()::text,'-','');
   update quiz_private.rooms x set players=r.players||jsonb_build_object(t,jsonb_build_object('name',name,'score',0)) where x.code=r.code;
   return jsonb_build_object('code',r.code,'token',t);
 end if;
 if t<>r.host and not (r.players ? t) then raise exception 'Room or session not found'; end if;
 if p_action in ('start','continue') and t<>r.host then raise exception 'Host only'; end if;
 n:=jsonb_array_length(r.questions);
 -- Transition after reveal; one transaction locks the room throughout.
 if r.phase='reveal' and tm>=r.deadline then
   if r.idx>=n then r.phase:='finished';r.deadline:=null;
   elsif r.questions->(r.idx-1)->>'round'<>r.questions->r.idx->>'round' then r.phase:='break';r.deadline:=null;
   else r.idx:=r.idx+1;r.phase:='question';r.deadline:=tm+make_interval(secs=>r.seconds);r.answers:='{}';r.awards:='{}'; end if;
 end if;
 if p_action='start' then
   if r.phase<>'lobby' or r.players='{}' then raise exception 'Cannot start yet'; end if;
   r.idx:=1;r.phase:='question';r.deadline:=tm+make_interval(secs=>r.seconds);
 elsif p_action='continue' then
   if r.phase<>'break' then raise exception 'Not at a round break'; end if;
   r.idx:=r.idx+1;r.phase:='question';r.deadline:=tm+make_interval(secs=>r.seconds);r.answers:='{}';r.awards:='{}';
 end if;
 q:=r.questions->(r.idx-1);
 if p_action='answer' then
   if not (r.players ? t) or r.phase<>'question' or tm>=r.deadline or (p_data->>'number')::int is distinct from r.idx then raise exception 'Answer window closed'; end if;
   if r.answers ? t then raise exception 'Answer already locked'; end if;
   a:=btrim(coalesce(p_data->>'answer',''));
   if length(a)<1 or length(a)>160 then raise exception 'Enter an answer'; end if;
   if q->>'type'='choice' and not (q->'options' ? a) then raise exception 'Choose a listed answer'; end if;
   if q->>'type'='number' then
     a:=replace(a,',','');
     if a !~ '^[+-]?[0-9]+([.][0-9]+)?$' or length(a)>35 then raise exception 'Enter a finite number'; end if;
     if abs(a::numeric)>1e18 then raise exception 'Number out of range'; end if;
   end if;
   r.answers:=r.answers||jsonb_build_object(t,a);
 end if;
 if r.phase='question' and (tm>=r.deadline or (select count(*) from jsonb_each(r.answers))=(select count(*) from jsonb_each(r.players))) then
   if q->>'type'='number' then select min(abs(e.value::numeric-(q->>'answer')::numeric)) into best from jsonb_each_text(r.answers) e; end if;
   for k,v in select key,value from jsonb_each(r.players) loop
     award:=0;a:=r.answers->>k;
     if a is not null then
       if q->>'type'='number' then
         if abs(a::numeric-(q->>'answer')::numeric)=best then award:=100;end if;
       elsif quiz_private.normalise(a)=quiz_private.normalise(q->>'answer') or exists(select 1 from jsonb_array_elements_text(coalesce(q->'aliases','[]')) al where quiz_private.normalise(al)=quiz_private.normalise(a)) then award:=100;end if;
     end if;
     r.awards:=r.awards||jsonb_build_object(k,award);
     r.players:=jsonb_set(r.players,array[k,'score'],to_jsonb((v->>'score')::int+award));
   end loop;
   r.phase:='reveal';r.deadline:=tm+interval '8 seconds';
 end if;
 update quiz_private.rooms x set phase=r.phase,idx=r.idx,deadline=r.deadline,players=r.players,answers=r.answers,awards=r.awards where x.code=r.code;
 outj:=jsonb_build_object('code',r.code,'mode',r.mode,'phase',r.phase,'number',r.idx,'total',n,'remaining',greatest(0,ceil(extract(epoch from r.deadline-clock_timestamp()))),'host',t=r.host,'players',coalesce((select jsonb_agg(e.value order by (e.value->>'score')::int desc,e.value->>'name') from jsonb_each(r.players)e),'[]'),'submitted',(select count(*) from jsonb_each(r.answers)),'joined',r.players ? t,'locked',r.answers ? t,'my_name',r.players->t->>'name','my_score',coalesce((r.players->t->>'score')::int,0));
 if r.phase in ('question','reveal','break') then outj:=outj||jsonb_build_object('question',q-'answer'-'aliases'-'fact'); end if;
 if r.phase in ('reveal','break') then outj:=outj||jsonb_build_object('answer',q->'answer','fact',q->>'fact','my_award',coalesce((r.awards->>t)::int,0)); end if;
 return outj;
end $fn$;
revoke all on function public.christmas_quiz_action(text,jsonb) from public, anon, authenticated;
grant execute on function public.christmas_quiz_action(text,jsonb) to service_role;
