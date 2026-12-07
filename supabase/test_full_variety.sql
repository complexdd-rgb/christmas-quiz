begin;
do $test$
declare h jsonb; p jsonb; s jsonb; ps jsonb:='[]'; names jsonb:='{}'; i int; j int; q jsonb; a text; pack jsonb; picks text[]; expected int:=0;
begin
 h:=public.christmas_quiz_action('create','{"mode":"team","seconds":20,"pack":"demo-v4"}');
 for j in 1..10 loop p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Test '||j));ps:=ps||jsonb_build_array(p);names:=names||jsonb_build_object('Test '||j,p);end loop;
 s:=public.christmas_quiz_action('start',h);
 perform public.christmas_quiz_action('joker',ps->0||'{"number":1}');
 select questions into pack from quiz_private.packs where id='demo-v4';
 if jsonb_array_length(pack)<>27 then raise exception 'pack count';end if;
 for i in 1..jsonb_array_length(pack) loop
   q:=pack->(i-1);s:=public.christmas_quiz_action('state',h);
   if s->>'phase'<>'question' or (s->>'number')::int<>i or s?'answer' or (s->'question')?'answer' or (s->'question')?'answer_map' or (s->'question')?'survey_counts' or (s->'question')?'answer_aliases' then raise exception 'bad state at %',i;end if;
   if q->>'type'='draft' then
     select array_agg(key order by key) into picks from jsonb_each(q->'answer_map');
     for j in 1..10 loop
       p:=names->(s->>'draft_turn');if p is null then raise exception 'missing draft player';end if;
       s:=public.christmas_quiz_action('answer',p||jsonb_build_object('number',i,'answer',picks[j]));
     end loop;
   else
     for j in 0..9 loop
       a:=case when j=0 and q->>'type' in ('unique','ranked') then (select key from jsonb_each(q->'answer_map') order by (value::text)::int desc,key limit 1) when j=0 and q->>'type'='survey' then (select key from jsonb_each(q->'survey_counts') order by (value::text)::int desc,key limit 1) when j=0 then q->>'answer' when q->>'type'='number' then ((q->>'answer')::numeric+j)::text when q->>'type'='choice' then (select x from jsonb_array_elements_text(q->'options') x where x<>q->>'answer' limit 1) else 'wrong' end;
       perform public.christmas_quiz_action('answer',(ps->j)||jsonb_build_object('number',i,'answer',a));
     end loop;
   end if;
   expected:=expected+case when q->>'round'='General knowledge' then 200 when q->>'type'='survey' then 35 else 100 end;
   s:=public.christmas_quiz_action('state',ps->0);
   if s->>'phase'<>'reveal' or (s->>'my_score')::int<>expected then raise exception 'wrong score at %: %',i,s;end if;
   update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';
   s:=public.christmas_quiz_action('state',h);
   if s->>'phase'='break' then s:=public.christmas_quiz_action('continue',h);end if;
 end loop;
 if s->>'phase'<>'finished' or (s->'players'->0->>'score')::int<>2935 then raise exception 'wrong final %',s;end if;
 if exists(select 1 from jsonb_array_elements(s->'players') as e(value) where e.value->>'name'<>'Test 1' and (e.value->>'score')::int<>200) then raise exception 'unexpected opposing score';end if;
end $test$;
select 'Full 27-question game with 10 players passed; 270 submissions, final winning score 2935' as result;
rollback;