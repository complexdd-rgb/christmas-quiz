begin;
do $test$
declare h jsonb;p jsonb;b jsonb;c jsonb;s jsonb;bad boolean;
begin
 h:=public.christmas_quiz_action('create','{"pack":"demo-v4","rounds":["General knowledge","Christmas"],"auto_rounds":true,"mystery_final":true,"tiebreak_enabled":false,"joker_enabled":false}');
 p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Alpha'));b:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Beta'));c:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Duplicate'));
 bad:=false;begin perform public.christmas_quiz_action('remove',p||'{"name":"Duplicate"}');exception when others then bad:=true;end;if not bad then raise exception 'unauthorised remove';end if;
 s:=public.christmas_quiz_action('remove',h||'{"name":"Duplicate"}');if jsonb_array_length(s->'players')<>2 then raise exception 'remove failed';end if;
 s:=public.christmas_quiz_action('start',h);if s->>'phase'<>'intro' or s?'question' or s->>'next_round'<>'General knowledge' then raise exception 'intro failed';end if;
 update quiz_private.rooms set deadline=clock_timestamp()-interval '1 second' where code=h->>'code';
 s:=public.christmas_quiz_action('state',p);if s->>'phase'<>'question' or s?'distribution' then raise exception 'intro transition or early distribution';end if;
 perform public.christmas_quiz_action('answer',p||'{"number":1,"answer":"France"}');s:=public.christmas_quiz_action('answer',b||'{"number":1,"answer":"Italy"}');
 if s->>'phase'<>'reveal' or jsonb_array_length(s->'distribution')<2 then raise exception 'distribution failed';end if;
 s:=public.christmas_quiz_action('pause',h);
 bad:=false;begin perform public.christmas_quiz_action('adjust',p||'{"number":1,"name":"Beta","points":100}');exception when others then bad:=true;end;if not bad then raise exception 'unauthorised adjust';end if;
 perform public.christmas_quiz_action('adjust',h||'{"number":1,"name":"Beta","points":100}');
 s:=public.christmas_quiz_action('resume',h);if (s->'players'->1->>'score')::int<>100 then raise exception 'adjust score wrong';end if;
 update quiz_private.rooms set idx=3,phase='reveal',deadline=clock_timestamp()-interval '1 second' where code=h->>'code';
 s:=public.christmas_quiz_action('state',h);if s->>'phase'<>'break' or s->>'next_round'<>'Christmas' or (s->>'remaining')::int not between 11 and 12 or not(s?'movement') then raise exception 'auto break failed';end if;
 perform public.christmas_quiz_action('pause',h);s:=public.christmas_quiz_action('resume',h);if s->>'phase'<>'break' then raise exception 'break pause failed';end if;
 update quiz_private.rooms set deadline=clock_timestamp()-interval '1 second' where code=h->>'code';
 s:=public.christmas_quiz_action('state',p);if s->>'phase'<>'question' or (s->>'number')::int<>4 or not(s->>'hidden_board')::boolean or s->>'my_score' is not null or s->'players'->0->>'score' is not null then raise exception 'mystery failed';end if;
 update quiz_private.rooms set idx=6,phase='reveal',deadline=clock_timestamp()-interval '1 second' where code=h->>'code';
 s:=public.christmas_quiz_action('state',h);if s->>'phase'<>'finished' or jsonb_array_length(s->'stats')<>2 or jsonb_array_length(s->'corrections')<>1 or (s->'stats'->0->>'best_streak')::int<>1 then raise exception 'final stats failed';end if;
end $test$;
select 'auto intro, round break, pause, mystery, distributions, host controls, scoring corrections and stats passed' as result;
rollback;