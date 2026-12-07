begin;
do $test$
declare h jsonb;p jsonb;s jsonb;ps jsonb:='[]';i int;j int;q jsonb;a text;pack jsonb;submissions int:=0; pc text;
begin
 -- Clone private pack under an ephemeral random code. No real access key in the source repository.
 select questions into pack from quiz_private.packs where title='The Big Quiz of 2026 — 30-minute family edition';
 if jsonb_array_length(pack)<>36 then raise exception 'wrong family pack';end if;
 pc:=replace(gen_random_uuid()::text,'-','');
 insert into quiz_private.packs(id,title,questions,private_key) values('test-'||gen_random_uuid()::text,'Ephemeral test pack',pack,encode(sha256(convert_to(pc,'UTF8')),'hex'));
 h:=public.christmas_quiz_action('create',jsonb_build_object('pack','private','pack_code',pc,'mode','individual','seconds',30,'reveal_seconds',12,'joker_enabled',false,'tiebreak_enabled',true,'auto_rounds',true,'mystery_final',true));
 for j in 1..10 loop p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Rehearsal '||j));ps:=ps||jsonb_build_array(p);end loop;
 s:=public.christmas_quiz_action('start',h);if s->>'phase'<>'intro' or s?'question' then raise exception 'intro fail';end if;
 update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';s:=public.christmas_quiz_action('state',h);
 for i in 1..36 loop
  q:=pack->(i-1);s:=public.christmas_quiz_action('state',h);
  if s->>'phase'<>'question' or (s->>'number')::int<>i or s?'distribution' or s?'answer' or (s->'question')?'answer' or (s->'question')?'source' then raise exception 'state fail at %',i;end if;
  for j in 0..9 loop
   a:=case when j=0 then q->>'answer' when q->>'type'='number' then ((q->>'answer')::numeric+j)::text else (select x from jsonb_array_elements_text(q->'options')x where x<>q->>'answer' limit 1) end;
   perform public.christmas_quiz_action('answer',(ps->j)||jsonb_build_object('number',i,'answer',a));submissions:=submissions+1;
  end loop;
  s:=public.christmas_quiz_action('state',ps->0);
  if s->>'phase'<>'reveal' or (i<31 and (s->>'my_score')::int<>100*i) or (i>=31 and (not(s->>'hidden_board')::boolean or s->>'my_score' is not null)) then raise exception 'score/mystery fail at %',i;end if;
  if q->>'type'='choice' and (select sum((e->>'count')::int) from jsonb_array_elements(s->'distribution')e)<>10 then raise exception 'distribution fail at %',i;end if;
  update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';
  s:=public.christmas_quiz_action('state',h);if s->>'phase'='break' then update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';s:=public.christmas_quiz_action('state',h);end if;
 end loop;
 if submissions<>360 or s->>'phase'<>'finished' or (s->'players'->0->>'score')::int<>3600 or (s->'stats'->0->>'best_streak')::int<>36 or (s->'stats'->0->>'scoring_answers')::int<>36 or jsonb_array_length(s->'stats'->0->'rounds')<>6 then raise exception 'final scoring/statistics';end if;
end $test$;
select '36-question 10-player automatic family quiz passed: 360 submissions, final-round secrecy, distributions, awards, final scores' as result;
rollback;