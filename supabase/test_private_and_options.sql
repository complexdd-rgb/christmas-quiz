begin;
do $test$
declare h jsonb;p jsonb;s jsonb; denied boolean; pc text:=replace(gen_random_uuid()::text,'-',''); private_id text:='test-'||gen_random_uuid()::text;
begin
 insert into quiz_private.packs(id,title,private_key,questions) values(private_id,'Private test pack',encode(sha256(convert_to(pc,'UTF8')),'hex'),'[{"round":"Secret round","type":"text","prompt":"Test private question","answer":"test secret","source":"private source"}]');
 denied:=false;begin perform public.christmas_quiz_action('create',jsonb_build_object('pack',private_id));exception when others then denied:=true;end;if not denied then raise exception 'private id bypass';end if;
 denied:=false;begin perform public.christmas_quiz_action('create','{"pack":"private","pack_code":"00000000000000000000000000000000"}');exception when others then denied:=true;end;if not denied then raise exception 'wrong code accepted';end if;
 h:=public.christmas_quiz_action('create',jsonb_build_object('pack','private','pack_code',upper(pc),'seconds',30));
 p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Tester'));
 s:=public.christmas_quiz_action('start',h);
 if s->>'pack_title'<>'Private test pack' or s->'question'?'answer' or s->'question'?'source' or s?'pack_code' or s?'private_key' then raise exception 'private state leak';end if;
 h:=public.christmas_quiz_action('create','{"pack":"demo-v4","rounds":["Picture round","General knowledge"],"joker_enabled":false,"tiebreak_enabled":false,"reveal_seconds":16}');
 p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Tester'));
 s:=public.christmas_quiz_action('start',h);if (s->>'total')::int<>5 or (s->>'round_count')::int<>2 or s->'question'->>'round'<>'General knowledge' or (s->>'joker_enabled')::boolean or (s->>'tiebreak_enabled')::boolean then raise exception 'room options not applied %',s;end if;
 s:=public.christmas_quiz_action('state',p);if (s->>'can_joker')::boolean then raise exception 'joker enabled';end if;
 s:=public.christmas_quiz_action('answer',p||'{"number":1,"answer":"France"}');if (s->>'remaining')::int not between 15 and 16 or (s->>'my_award')::int<>100 then raise exception 'reveal timing';end if;
 denied:=false;begin perform public.christmas_quiz_action('create','{"pack":"demo-v4","rounds":["Imaginary round"]}');exception when others then denied:=true;end;if not denied then raise exception 'unknown round accepted';end if;
end $test$;
select 'private pack access, secret metadata, round selection and configuration passed' as result;
rollback;