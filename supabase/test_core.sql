begin;
do $test$
declare h jsonb; p jsonb; s jsonb; ps jsonb:='[]'; i int; j int; q jsonb; a text; denied boolean; pack jsonb;
begin
 h:=public.christmas_quiz_action('create','{"mode":"team","seconds":20}');
 for j in 1..10 loop p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Test '||j));ps:=ps||jsonb_build_array(p);end loop;
 denied:=false;begin perform public.christmas_quiz_action('start',ps->0);exception when others then denied:=true;end;if not denied then raise exception 'unauthorised start';end if;
 denied:=false;begin perform public.christmas_quiz_action('state',jsonb_build_object('code',h->>'code','token','invalid'));exception when others then denied:=true;end;if not denied then raise exception 'unauthorised state';end if;
 s:=public.christmas_quiz_action('start',h);select questions into pack from quiz_private.packs where id='demo-v1';
 for i in 1..jsonb_array_length(pack) loop
  q:=pack->(i-1);s:=public.christmas_quiz_action('state',h);
  if s->>'phase'<>'question' or (s->>'number')::int<>i or s?'answer' or (s->'question')?'answer' then raise exception 'invalid question state %',s;end if;
  for j in 0..9 loop
   a:=case when j=0 then q->>'answer' when q->>'type'='number' then ((q->>'answer')::numeric+j)::text when q->>'type'='choice' then (select x from jsonb_array_elements_text(q->'options') x where x<>q->>'answer' limit 1) else 'wrong' end;
   s:=public.christmas_quiz_action('answer',(ps->j)||jsonb_build_object('number',i,'answer',a));
   if j=0 then denied:=false;begin perform public.christmas_quiz_action('answer',(ps->j)||jsonb_build_object('number',i,'answer',a));exception when others then denied:=true;end;if not denied then raise exception 'duplicate accepted';end if;end if;
  end loop;
  s:=public.christmas_quiz_action('state',ps->0);if s->>'phase'<>'reveal' or (s->>'my_score')::int<>i*100 then raise exception 'score fail %',s;end if;
  update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';
  s:=public.christmas_quiz_action('state',h);if s->>'phase'='break' then s:=public.christmas_quiz_action('continue',h);end if;
 end loop;
 if s->>'phase'<>'finished' then raise exception 'not finished';end if;
 h:=public.christmas_quiz_action('create','{"mode":"individual","seconds":20}');p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Timeout'));perform public.christmas_quiz_action('start',h);
 update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';
 s:=public.christmas_quiz_action('state',p);if s->>'phase'<>'reveal' or (s->>'my_score')::int<>0 then raise exception 'timeout failure';end if;
end $test$;
select 'full 10-player game and timeout passed' as result;
rollback;