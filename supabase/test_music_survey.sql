begin;
do $test$
declare h jsonb;p jsonb;q jsonb;s jsonb;
begin
 h:=public.christmas_quiz_action('create','{"mode":"team","seconds":30,"pack":"demo-v4"}');
 p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Alpha'));
 q:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Beta'));
 s:=public.christmas_quiz_action('start',h);if (s->>'total')::int<>27 then raise exception 'wrong pack length';end if;
 update quiz_private.rooms set idx=25,phase='question',deadline=clock_timestamp()+interval '30 seconds',answers='{}',awards='{}' where code=h->>'code';
 s:=public.christmas_quiz_action('state',p);if s->'question'->>'media'<>'a01' or (s->'question')?'answer' then raise exception 'audio metadata fail';end if;
 update quiz_private.rooms set idx=27,phase='question',deadline=clock_timestamp()+interval '30 seconds',answers='{}',awards='{}' where code=h->>'code';
 s:=public.christmas_quiz_action('state',p);if not (s->'question'->>'survey_demo')::boolean or (s->'question')?'survey_counts' or (s->'question')?'answer_aliases' then raise exception 'survey secrecy failed';end if;
 perform public.christmas_quiz_action('answer',p||'{"number":27,"answer":"Roasties"}');
 perform public.christmas_quiz_action('answer',q||'{"number":27,"answer":"Pigs in blankets"}');
 s:=public.christmas_quiz_action('state',p);if (s->>'my_award')::int<>35 then raise exception 'survey alias score';end if;
 s:=public.christmas_quiz_action('state',q);if (s->>'my_award')::int<>7 then raise exception 'survey count score';end if;
end $test$;
select 'music metadata, survey score and answer secrecy passed' as result;
rollback;