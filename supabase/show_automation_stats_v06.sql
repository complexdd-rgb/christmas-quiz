alter table quiz_private.rooms add column auto_rounds boolean not null default false,add column mystery_final boolean not null default false,add column history jsonb not null default '{}',add column corrections jsonb not null default '[]';
create function quiz_private.game_stats(p_players jsonb,p_history jsonb) returns jsonb language sql security invoker set search_path='' as $stats$
with participants as (select key tok,value->>'name' name,(value->>'score')::int score from jsonb_each(p_players)),
answers as (select p.tok,h.key::int number,h.value->>'round' round,(h.value->'awards'->>p.tok)::int points from participants p cross join jsonb_each(p_history) h where (h.value->'awards') ? p.tok and not coalesce((h.value->>'tie')::boolean,false)),
round_totals as (select tok,round,sum(points) points,count(*) filter(where points>0) scoring,count(*) questions from answers group by tok,round),
groups as (select *,sum(case when points=0 then 1 else 0 end) over(partition by tok order by number) grp from answers),
streaks as (select tok,max(len) best from (select tok,grp,count(*) filter(where points>0) len from groups group by tok,grp)x group by tok),
ranks as (select p.*,rank() over(order by p.score desc) final_rank,rank() over(order by coalesce((select rt.points from round_totals rt where rt.tok=p.tok and rt.round=(select round from answers order by number limit 1)),0) desc) first_rank from participants p)
select coalesce(jsonb_agg(jsonb_build_object('name',p.name,'score',p.score,'rank',p.final_rank,'climbed',p.first_rank-p.final_rank,'questions',(select count(*) from answers a where a.tok=p.tok),'scoring_answers',(select count(*) from answers a where a.tok=p.tok and a.points>0),'best_streak',coalesce((select best from streaks s where s.tok=p.tok),0),'rounds',coalesce((select jsonb_agg(jsonb_build_object('round',rt.round,'points',rt.points,'scoring',rt.scoring,'questions',rt.questions) order by rt.round) from round_totals rt where rt.tok=p.tok),'[]')) order by p.final_rank,p.name),'[]') from ranks p
$stats$;
revoke all on function quiz_private.game_stats(jsonb,jsonb) from public,anon,authenticated;
grant execute on function quiz_private.game_stats(jsonb,jsonb) to service_role;
CREATE OR REPLACE FUNCTION public.christmas_quiz_action(p_action text, p_data jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
 r quiz_private.rooms%rowtype; room_code text; t text; name text; a text; q jsonb; k text; v jsonb; best numeric; delta numeric; award int; tm timestamptz; outj jsonb; num int; tries int; n int; mode_in text; secs int; pack_id text; eligible_count int; top_score int; top_tokens jsonb; first_round boolean; normal text; remaining int; draft_active text; player_count int; raw_answer text; draft_claims jsonb; selected_questions jsonb; round_filter jsonb; reveal_secs int; joker_setting boolean; tie_setting boolean; pack_title text; next_round text; round_num int; round_count int; selected_tiebreak jsonb; auto_setting boolean; mystery_setting boolean; pk text; correction int; old_award int; hidden boolean; public_players jsonb;
begin
 if p_action not in ('create','join','state','start','continue','answer','pause','resume','joker','remove','adjust') or jsonb_typeof(p_data) is distinct from 'object' then raise exception 'Invalid action'; end if;
 tm:=clock_timestamp();
 if p_action='create' then
   pack_id:=coalesce(p_data->>'pack','demo-v1');
   if pack_id='private' then
      if coalesce(p_data->>'pack_code','') !~ '^[A-Fa-f0-9]{32}$' then raise exception 'Invalid private pack code';end if;
      select p.id,p.title,p.questions,p.tiebreak_question into pack_id,pack_title,selected_questions,selected_tiebreak from quiz_private.packs p where p.private_key=encode(sha256(convert_to(lower(p_data->>'pack_code'),'UTF8')),'hex');
   elsif pack_id in ('demo-v1','demo-v2','demo-v3','demo-v4') then
      select p.title,p.questions,p.tiebreak_question into pack_title,selected_questions,selected_tiebreak from quiz_private.packs p where p.id=pack_id and p.private_key is null;
   else raise exception 'Unknown quiz pack';end if;
   if selected_questions is null then raise exception 'Quiz pack not found';end if;
   round_filter:=p_data->'rounds';
   if round_filter is not null then
      if pack_id not in ('demo-v1','demo-v2','demo-v3','demo-v4') or jsonb_typeof(round_filter)<>'array' or jsonb_array_length(round_filter) not between 1 and 20 then raise exception 'Invalid round selection';end if;
      if exists(select 1 from jsonb_array_elements_text(round_filter) x where not exists(select 1 from jsonb_array_elements(selected_questions) e where e->>'round'=x)) then raise exception 'Unknown round';end if;
      select jsonb_agg(e.value order by e.ord) into selected_questions from jsonb_array_elements(selected_questions) with ordinality e(value,ord) where round_filter ? (e.value->>'round');
   end if;
   if jsonb_array_length(selected_questions) not between 1 and 200 then raise exception 'Quiz pack is empty or too large';end if;
   reveal_secs:=coalesce((p_data->>'reveal_seconds')::int,8);if reveal_secs not in (8,12,16,20) then raise exception 'Invalid reveal time';end if;
   auto_setting:=coalesce((p_data->>'auto_rounds')::boolean,false);mystery_setting:=coalesce((p_data->>'mystery_final')::boolean,false);joker_setting:=pack_id<>'demo-v1' and coalesce((p_data->>'joker_enabled')::boolean,true);tie_setting:=pack_id<>'demo-v1' and coalesce((p_data->>'tiebreak_enabled')::boolean,true); mode_in:=coalesce(p_data->>'mode','individual'); secs:=coalesce((p_data->>'seconds')::int,30);
   if mode_in not in ('individual','team') or secs not in (20,30,45,60) then raise exception 'Invalid settings'; end if;
   -- Bound room creation and lifetime. Anonymous room creation is intentionally public through the gateway.
   perform pg_advisory_xact_lock(912251226);
   delete from quiz_private.rooms where created_at < tm-interval '24 hours';
   if (select count(*) from quiz_private.rooms where created_at > tm-interval '1 hour')>=30 then raise exception 'Room creation limit reached'; end if;
   t:=replace(gen_random_uuid()::text,'-','')||replace(gen_random_uuid()::text,'-','');
   for tries in 1..20 loop
      room_code:=(100000+floor(random()*900000))::int::text;
      insert into quiz_private.rooms(code,host,mode,seconds,questions,advanced,reveal_seconds,joker_enabled,tiebreak_enabled,pack_title,tiebreak_question,auto_rounds,mystery_final) values(room_code,t,mode_in,secs,selected_questions,pack_id<>'demo-v1',reveal_secs,joker_setting,tie_setting,coalesce(pack_title,'Christmas quiz'),selected_tiebreak,auto_setting,mystery_setting) on conflict do nothing;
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
 if p_action in ('start','continue','pause','resume','remove','adjust') and t<>r.host then raise exception 'Host only'; end if;
 n:=jsonb_array_length(r.questions);
 if p_action='remove' then
   if r.phase<>'lobby' then raise exception 'Remove players before starting';end if;
   select e.key into pk from jsonb_each(r.players)e where e.value->>'name'=p_data->>'name';if pk is null then raise exception 'Player not found';end if;r.players:=r.players-pk;
 elsif p_action='adjust' then
   if r.phase<>'paused' or r.paused_phase not in ('reveal','break') or (p_data->>'number')::int is distinct from r.idx or not(r.history ? r.idx::text) then raise exception 'Pause the reveal to correct its score';end if;
   select e.key into pk from jsonb_each(r.players)e where e.value->>'name'=p_data->>'name';if pk is null or not((r.history->r.idx::text->'awards') ? pk) then raise exception 'Player not eligible';end if;
   correction:=(p_data->>'points')::int;if correction is null or correction not between 0 and (case when coalesce((r.history->r.idx::text->>'tie')::boolean,false) then 1 when r.players->pk->>'joker_round'=r.history->r.idx::text->>'round' then 200 else 100 end) then raise exception 'Invalid corrected score';end if;
   old_award:=(r.awards->>pk)::int;r.awards:=jsonb_set(r.awards,array[pk],to_jsonb(correction));r.players:=jsonb_set(r.players,array[pk,'score'],to_jsonb((r.players->pk->>'score')::int+correction-old_award));r.history:=jsonb_set(r.history,array[r.idx::text,'awards',pk],to_jsonb(correction));r.corrections:=r.corrections||jsonb_build_array(jsonb_build_object('question',r.idx,'name',p_data->>'name','old',old_award,'new',correction));
 end if;
 if p_action='pause' then
   if r.phase not in ('question','reveal','intro','break') or (r.deadline is not null and tm>=r.deadline) then raise exception 'Cannot pause now'; end if;
   r.paused_phase:=r.phase;r.paused_seconds:=case when r.deadline is null then null else greatest(1,ceil(extract(epoch from r.deadline-tm))::int) end;r.phase:='paused';r.deadline:=null;
 elsif p_action='resume' then
   if r.phase<>'paused' then raise exception 'Game is not paused';end if;
   r.phase:=r.paused_phase;r.deadline:=case when r.paused_seconds is null then null else tm+make_interval(secs=>r.paused_seconds) end;r.paused_phase:=null;r.paused_seconds:=null;
 end if;
 -- Transition after reveal; one transaction locks the room throughout.
 if r.phase='reveal' and tm>=r.deadline then
   if r.idx>=n then
      select max((e.value->>'score')::int) into top_score from jsonb_each(r.players)e;
      select coalesce(jsonb_agg(e.key),'[]') into top_tokens from jsonb_each(r.players)e where (e.value->>'score')::int=top_score;
      if r.advanced and r.tiebreak_enabled and r.tie_tokens='[]' and jsonb_array_length(top_tokens)>1 then
        r.tie_tokens:=top_tokens;r.questions:=r.questions||jsonb_build_array(coalesce(r.tiebreak_question,jsonb_build_object('round','Tiebreaker','type','number','prompt','How many seconds are in exactly one week?','answer',604800,'fact','7 × 24 × 60 × 60 = 604,800.'))||jsonb_build_object('round','Tiebreaker','type','number','tiebreaker',true));n:=n+1;r.phase:='break';r.deadline:=case when r.auto_rounds then tm+interval '12 seconds' else null end;
      else r.phase:='finished';r.deadline:=null;end if;
   elsif r.questions->(r.idx-1)->>'round'<>r.questions->r.idx->>'round' then r.phase:='break';r.deadline:=case when r.auto_rounds then tm+interval '12 seconds' else null end;
   else r.idx:=r.idx+1;r.phase:='question';r.deadline:=tm+make_interval(secs=>r.seconds);r.answers:='{}';r.awards:='{}'; end if;
 end if;
 if p_action='start' then
   if r.phase<>'lobby' or r.players='{}' then raise exception 'Cannot start yet'; end if;
   if r.auto_rounds then r.phase:='intro';r.deadline:=tm+interval '5 seconds';else r.idx:=1;r.phase:='question';r.deadline:=tm+make_interval(secs=>r.seconds);end if;
 elsif p_action='continue' or (p_action='state' and r.phase in ('break','intro') and r.auto_rounds and tm>=r.deadline) then
   if r.phase not in ('break','intro') then raise exception 'Not at a round break'; end if;
   r.idx:=r.idx+1;r.phase:='question';r.deadline:=tm+make_interval(secs=>r.seconds);r.answers:='{}';r.awards:='{}';
 end if;
 q:=case when r.idx>0 then r.questions->(r.idx-1) else null end;
 if q->>'type'='draft' and r.phase='question' then
   if r.draft_idx is distinct from r.idx then
     r.draft_idx:=r.idx;r.draft_pos:=0;r.draft_display:='{}';
     select count(*) into player_count from jsonb_each(r.players);
     select coalesce(jsonb_agg(e.key order by ((e.ord-1+player_count-((r.idx-1)%player_count))%player_count)),'[]') into r.draft_order from (select key,row_number() over(order by value->>'name',key) ord from jsonb_each(r.players))e;
   end if;
   draft_active:=r.draft_order->>r.draft_pos;
   if p_action='state' and draft_active is not null and tm>=r.deadline then
     r.answers:=r.answers||jsonb_build_object(draft_active,'');r.draft_pos:=r.draft_pos+1;draft_active:=r.draft_order->>r.draft_pos;r.deadline:=tm+make_interval(secs=>r.seconds);
   end if;
 end if;
 first_round:=r.idx=1 or (r.idx>1 and (r.questions->(r.idx-2)->>'round') is distinct from (q->>'round'));
 if p_action='joker' then
  if not r.advanced or not r.joker_enabled or not (r.players ? t) or r.phase<>'question' or tm>=r.deadline or not first_round or (r.answers ? t) or (r.players->t ? 'joker_round') or coalesce((q->>'tiebreaker')::boolean,false) or (p_data->>'number')::int is distinct from r.idx then raise exception 'Joker unavailable';end if;
  r.players:=jsonb_set(r.players,array[t,'joker_round'],to_jsonb(q->>'round'));
 end if;
 if p_action='answer' then
   if not (r.players ? t) or r.phase<>'question' or tm>=r.deadline or (p_data->>'number')::int is distinct from r.idx then raise exception 'Answer window closed'; end if;
   if coalesce((q->>'tiebreaker')::boolean,false) and not (r.tie_tokens ? t) then raise exception 'Tiebreaker is for tied leaders only';end if;
   if q->>'type'='draft' and t is distinct from draft_active then raise exception 'Wait for your draft turn';end if;
   if r.answers ? t then raise exception 'Answer already locked'; end if;
   a:=btrim(coalesce(p_data->>'answer',''));
   if length(a)<1 or length(a)>160 then raise exception 'Enter an answer'; end if;
   if q->>'type'='choice' and not (q->'options' ? a) then raise exception 'Choose a listed answer'; end if;
   if q->>'type'='number' then
     a:=replace(a,',','');
     if a !~ '^[+-]?[0-9]+([.][0-9]+)?$' or length(a)>35 then raise exception 'Enter a finite number'; end if;
     if abs(a::numeric)>1e18 then raise exception 'Number out of range'; end if;
   end if;
   if q->>'type' in ('unique','ranked','draft','survey') then raw_answer:=a;a:=quiz_private.normalise(a);a:=coalesce(q->'answer_aliases'->>a,a);end if;
   if q->>'type'='draft' then
      if a='' then raise exception 'Enter a valid guess';end if;
      if exists(select 1 from jsonb_each_text(r.answers) e where e.value=a) then raise exception 'That answer is already claimed';end if;
      r.draft_display:=r.draft_display||jsonb_build_object(t,raw_answer);r.draft_pos:=r.draft_pos+1;draft_active:=r.draft_order->>r.draft_pos;r.deadline:=tm+make_interval(secs=>r.seconds);
   end if;
   r.answers:=r.answers||jsonb_build_object(t,a);
 end if;
 eligible_count:=case when coalesce((q->>'tiebreaker')::boolean,false) then jsonb_array_length(r.tie_tokens) else (select count(*) from jsonb_each(r.players)) end;
 if r.phase='question' and ((q->>'type'<>'draft' and tm>=r.deadline) or (select count(*) from jsonb_each(r.answers))=eligible_count) then
   if q->>'type'='number' then select min(abs(e.value::numeric-(q->>'answer')::numeric)) into best from jsonb_each_text(r.answers) e; end if;
   for k,v in select key,value from jsonb_each(r.players) loop
     award:=0;a:=r.answers->>k;
     if a is not null then
       if q->>'type'='number' then
         if abs(a::numeric-(q->>'answer')::numeric)=best then award:=case when coalesce((q->>'tiebreaker')::boolean,false) then 1 else 100 end;end if;
       elsif q->>'type'='unique' then
         if q->'answer_map' ? a and (select count(*) from jsonb_each_text(r.answers) e where e.value=a)=1 then award:=(q->'answer_map'->>a)::int;end if;
       elsif q->>'type' in ('ranked','draft') then award:=coalesce((q->'answer_map'->>a)::int,0);
       elsif q->>'type'='survey' then award:=coalesce(round(100::numeric*(q->'survey_counts'->>a)::numeric/nullif((q->>'survey_n')::numeric,0))::int,0);
       elsif quiz_private.normalise(a)=quiz_private.normalise(q->>'answer') or exists(select 1 from jsonb_array_elements_text(coalesce(q->'aliases','[]')) al where quiz_private.normalise(al)=quiz_private.normalise(a)) then award:=100;end if;
     end if;
     if v->>'joker_round'=q->>'round' and not coalesce((q->>'tiebreaker')::boolean,false) then award:=award*2;end if;
     r.awards:=r.awards||jsonb_build_object(k,award);
     r.players:=jsonb_set(r.players,array[k,'score'],to_jsonb((v->>'score')::int+award));
   end loop;
   r.history:=r.history||jsonb_build_object(r.idx::text,jsonb_build_object('round',q->>'round','awards',case when coalesce((q->>'tiebreaker')::boolean,false) then (select coalesce(jsonb_object_agg(e.key,e.value),'{}') from jsonb_each(r.awards)e where r.tie_tokens ? e.key) else r.awards end,'tie',coalesce((q->>'tiebreaker')::boolean,false)));
 r.phase:='reveal';r.deadline:=tm+make_interval(secs=>r.reveal_seconds);
 end if;
 update quiz_private.rooms x set phase=r.phase,idx=r.idx,deadline=r.deadline,players=r.players,answers=r.answers,awards=r.awards,questions=r.questions,tie_tokens=r.tie_tokens,paused_phase=r.paused_phase,paused_seconds=r.paused_seconds,draft_idx=r.draft_idx,draft_order=r.draft_order,draft_pos=r.draft_pos,draft_display=r.draft_display,history=r.history,corrections=r.corrections where x.code=r.code;
 hidden:=coalesce(r.mystery_final and r.idx>0 and r.phase<>'finished' and (coalesce((q->>'tiebreaker')::boolean,false) or q->>'round'=(select e.value->>'round' from jsonb_array_elements(r.questions) with ordinality e(value,ord) where not coalesce((e.value->>'tiebreaker')::boolean,false) order by e.ord desc limit 1)),false);
 if hidden then select coalesce(jsonb_agg(jsonb_build_object('name',e.value->>'name','score',null) order by e.value->>'name'),'[]') into public_players from jsonb_each(r.players)e;
 else select coalesce(jsonb_agg(e.value-'joker_round' order by (e.value->>'score')::int desc,e.value->>'name'),'[]') into public_players from jsonb_each(r.players)e;end if;
 outj:=jsonb_build_object('code',r.code,'mode',r.mode,'phase',r.phase,'number',r.idx,'total',n,'remaining',greatest(0,ceil(extract(epoch from r.deadline-clock_timestamp()))),'host',t=r.host,'players',public_players,'submitted',(select count(*) from jsonb_each(r.answers)),'joined',r.players ? t,'locked',r.answers ? t,'my_name',r.players->t->>'name','my_score',coalesce((r.players->t->>'score')::int,0));
 outj:=outj||jsonb_build_object('advanced',r.advanced,'paused_seconds',r.paused_seconds,'eligible_count',eligible_count,'can_answer',(r.players ? t) and (not coalesce((q->>'tiebreaker')::boolean,false) or r.tie_tokens ? t) and (coalesce(q->>'type','')<>'draft' or t is not distinct from draft_active),'joker_round',r.players->t->>'joker_round','can_joker',coalesce(r.advanced and r.joker_enabled and (r.players ? t) and r.phase='question' and first_round and not (r.answers ? t) and not (r.players->t ? 'joker_round') and not coalesce((q->>'tiebreaker')::boolean,false),false));
 if r.phase in ('question','reveal','break') then outj:=outj||jsonb_build_object('question',jsonb_strip_nulls(jsonb_build_object('round',q->'round','type',q->'type','prompt',q->'prompt','options',q->'options','media',q->'media','tiebreaker',q->'tiebreaker','survey_n',q->'survey_n','survey_demo',q->'survey_demo','clue_image',q->'clue_image','clue_melody',q->'clue_melody'))); end if;
 if q->>'type'='draft' and r.phase in ('question','reveal','break') then
  select coalesce(jsonb_agg(jsonb_build_object('name',r.players->(e.value)->>'name','answer',r.draft_display->>e.value,'skipped',coalesce(r.answers->>e.value,'')='','award',case when r.phase in ('reveal','break') then (r.awards->>e.value)::int else null end) order by e.ord),'[]') into draft_claims from jsonb_array_elements_text(r.draft_order) with ordinality e(value,ord) where r.answers ? e.value;
  outj:=outj||jsonb_build_object('draft_turn',case when r.phase='question' then r.players->draft_active->>'name' else null end,'draft_claims',draft_claims);
 end if;
 if r.phase in ('reveal','break') then outj:=outj||jsonb_build_object('answer',q->'answer','fact',q->>'fact','my_award',coalesce((r.awards->>t)::int,0)); end if;
 select count(distinct e.value->>'round') into round_count from jsonb_array_elements(r.questions)e;
 select count(distinct e.value->>'round') into round_num from jsonb_array_elements(r.questions) with ordinality e(value,ord) where e.ord<=r.idx;
 next_round:=case when r.phase in ('break','intro') then r.questions->r.idx->>'round' else null end;
 outj:=outj||jsonb_build_object('pack_title',r.pack_title,'round_count',round_count,'round_number',round_num,'next_round',next_round,'reveal_seconds',r.reveal_seconds,'seconds',r.seconds,'joker_enabled',r.advanced and r.joker_enabled,'tiebreak_enabled',r.advanced and r.tiebreak_enabled);
 outj:=outj||jsonb_build_object('auto_rounds',r.auto_rounds,'mystery_final',r.mystery_final,'hidden_board',hidden,'paused_phase',r.paused_phase);
 if r.phase='reveal' and q->>'type'='choice' then
 outj:=outj||jsonb_build_object('distribution',(select coalesce(jsonb_agg(jsonb_build_object('option',o.value,'count',(select count(*) from jsonb_each_text(r.answers)e where e.value=o.value)) order by o.ord),'[]') from jsonb_array_elements_text(q->'options') with ordinality o(value,ord)));
 end if;
 if r.phase='break' and not hidden then
 outj:=outj||jsonb_build_object('movement',(select coalesce(jsonb_agg(jsonb_build_object('name',x.name,'movement',x.prior_rank-x.current_rank)),'[]') from (select e.value->>'name' name,rank() over(order by (e.value->>'score')::int desc) current_rank,rank() over(order by (e.value->>'score')::int-coalesce((select sum((h.value->'awards'->>e.key)::int) from jsonb_each(r.history) h where h.value->>'round'=q->>'round'),0) desc) prior_rank from jsonb_each(r.players)e)x));
 end if;
 if r.phase='finished' then outj:=outj||jsonb_build_object('stats',quiz_private.game_stats(r.players,r.history),'corrections',r.corrections);end if;
 if r.phase in ('reveal','break') and r.players ? t and not hidden then
 select count(*) into num from jsonb_each(r.history) h where (h.value->'awards') ? t and not coalesce((h.value->>'tie')::boolean,false) and (h.value->'awards'->>t)::int>0 and h.key::int>(select coalesce(max(z.key::int),0) from jsonb_each(r.history) z where (z.value->'awards') ? t and coalesce((z.value->'awards'->>t)::int,0)=0);
 outj:=outj||jsonb_build_object('my_streak',num);
 end if;
 if hidden then outj:=outj||jsonb_build_object('my_score',null);end if;
 return outj;
end $function$
;
revoke all on function public.christmas_quiz_action(text,jsonb) from public,anon,authenticated;grant execute on function public.christmas_quiz_action(text,jsonb) to service_role;