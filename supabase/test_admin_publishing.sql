begin;
do $test$
declare pub jsonb; h jsonb; p jsonb; q jsonb;s jsonb;denied boolean; questions jsonb:='[{"round":"Rehearsal","type":"choice","prompt":"Sample question?","answer":"One","options":["One","Two"],"source":"test only"}]';
begin
 denied:=false;begin perform quiz_private.publish_pack('bad','[{"type":"choice","round":"Example","prompt":"Bad question","answer":"Not an option","options":["A","B"]}]');exception when others then denied:=true;end;if not denied then raise exception 'invalid pack accepted';end if;
 denied:=false;begin perform quiz_private.publish_pack('bad','[{"type":"survey","round":"Example","prompt":"Bad survey","answer":"Example","survey_n":10,"survey_counts":{"one":7,"two":5},"source":"test"}]');exception when others then denied:=true;end;if not denied then raise exception 'invalid survey accepted';end if;
 pub:=quiz_private.publish_pack('Private rehearsal',questions,'{"round":"Tiebreaker","type":"number","prompt":"Hidden private tiebreak test","answer":31415}');
 if length(pub->>'pack_code')<>32 or (pub->>'questions')::int<>1 then raise exception 'publisher result invalid';end if;
 if exists(select 1 from quiz_private.packs where id=pub->>'id' and (private_key=pub->>'pack_code' or private_key is null)) then raise exception 'plain key persisted';end if;
 h:=public.christmas_quiz_action('create',jsonb_build_object('pack','private','pack_code',pub->>'pack_code'));
 p:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Alpha'));q:=public.christmas_quiz_action('join',jsonb_build_object('code',h->>'code','name','Beta'));
 s:=public.christmas_quiz_action('start',h);if s::text like '%Hidden private tiebreak test%' or s::text like '%31415%' then raise exception 'tiebreak leak';end if;
 perform public.christmas_quiz_action('answer',p||'{"number":1,"answer":"One"}');perform public.christmas_quiz_action('answer',q||'{"number":1,"answer":"One"}');
 update quiz_private.rooms set deadline=clock_timestamp()-interval '1 second' where code=h->>'code';
 s:=public.christmas_quiz_action('state',h);if s->>'phase'<>'break' then raise exception 'tiebreak not triggered';end if;
 s:=public.christmas_quiz_action('continue',h);if s->'question'->>'prompt'<>'Hidden private tiebreak test' or s?'answer' or s->'question'?'answer' then raise exception 'private tiebreak wrong or exposed';end if;
 perform public.christmas_quiz_action('answer',p||'{"number":2,"answer":"31415"}');s:=public.christmas_quiz_action('answer',q||'{"number":2,"answer":"31414"}');if s->>'answer'<>'31415' then raise exception 'private tiebreak scoring';end if;
end $test$;
select 'admin publishing, validation, hashed code and private tiebreak passed' as result;
rollback;