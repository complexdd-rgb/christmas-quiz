begin;
do $test$
declare h jsonb; p jsonb; b jsonb; s jsonb; denied boolean:=false;
begin
 h:=public.christmas_quiz_action('create','{"pack":"demo-v2","rounds":["General knowledge"],"tiebreak_enabled":true,"joker_enabled":false}');
 p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Alpha'));
 b:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Beta'));
 perform public.christmas_quiz_action('start',h);
 update quiz_private.rooms set idx=3,phase='question',answers='{}',awards='{}',deadline=clock_timestamp()+interval '30 seconds' where code=h->>'code';
 perform public.christmas_quiz_action('answer',p||jsonb_build_object('number',3,'answer',(select questions->2->>'answer' from quiz_private.rooms where code=h->>'code')));
 perform public.christmas_quiz_action('answer',b||jsonb_build_object('number',3,'answer',(select questions->2->>'answer' from quiz_private.rooms where code=h->>'code')));
 update quiz_private.rooms set deadline=clock_timestamp()-interval '1 sec' where code=h->>'code';
 s:=public.christmas_quiz_action('state',h);if s->>'phase'<>'break' then raise exception 'Expected tie break';end if;
 perform public.christmas_quiz_action('pause',h);
 begin perform public.christmas_quiz_action('adjust',h||'{"number":3,"name":"Beta","points":0}');exception when others then if sqlerrm like 'Tiebreaker contestants already selected%' then denied:=true;else raise;end if;end;
 if not denied then raise exception 'Late correction accepted';end if;
 perform public.christmas_quiz_action('resume',h);s:=public.christmas_quiz_action('continue',h);
 if not coalesce((s->'question'->>'tiebreaker')::boolean,false) then raise exception 'Tiebreaker lost';end if;
end $test$;
select 'Late correction blocked after tiebreak qualification; game continues normally' as result;
rollback;