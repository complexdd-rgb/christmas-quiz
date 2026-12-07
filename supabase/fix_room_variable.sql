create or replace function public.christmas_quiz_action(p_action text,p_data jsonb) returns jsonb language plpgsql security invoker set search_path='' as $fn$
declare
 r quiz_private.rooms%rowtype; room_code text; t text; name text; a text; q jsonb; k text; v jsonb; best numeric; delta numeric; award int; tm timestamptz; outj jsonb; num int; tries int; n int; mode_in text; secs int;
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
      room_code:=(100000+floor(random()*900000))::int::text;
      insert into quiz_private.rooms(code,host,mode,seconds,questions) select room_code,t,mode_in,secs,questions from quiz_private.packs where id='demo-v1' on conflict do nothing;
      if found then return jsonb_build_object('code',room_code,'token',t); end if;
   end loop;
   raise exception 'Could not create room';
 end if;
 room_code:=p_data->>'code'; t:=coalesce(p_data->>'token','');
 select * into r from quiz_private.rooms x where x.code=room_code and x.created_at>tm-interval '24 hours' for update;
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
