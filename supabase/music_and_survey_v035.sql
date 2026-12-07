insert into quiz_private.packs(id,questions) values ('demo-v4',$pack$[{"fact":"France gifted the statue to the United States.","type":"choice","round":"General knowledge","answer":"France","prompt":"Which country gifted the Statue of Liberty to the United States?","options":["Germany","France","Italy","Spain"]},{"fact":"Jupiter is the largest planet.","type":"text","round":"General knowledge","answer":"Jupiter","prompt":"What is the largest planet in our solar system?","aliases":["jupiter"]},{"fact":"Cluedo is known as Clue in North America.","type":"choice","round":"General knowledge","answer":"Cluedo","prompt":"Which board game features a character called Colonel Mustard?","options":["Monopoly","Cluedo","Scrabble","Risk"]},{"fact":"The fifth gift is five gold rings.","type":"choice","round":"Christmas","answer":"Five gold rings","prompt":"In The Twelve Days of Christmas, what is given on the fifth day?","options":["Five gold rings","Five calling birds","Five French hens","Five turtle doves"]},{"fact":"Mistletoe is a traditional Christmas decoration.","type":"text","round":"Christmas","answer":"Mistletoe","prompt":"Which plant is traditionally hung up for a Christmas kiss?"},{"fact":"Donner means thunder in German.","type":"choice","round":"Christmas","answer":"Donner","prompt":"Which reindeer has a name meaning thunder in German?","options":["Dasher","Donner","Comet","Vixen"]},{"fact":"Kevin McCallister is played by Macaulay Culkin.","type":"text","round":"Film and television","answer":"McCallister","prompt":"What is the surname of Kevin, the boy left behind in Home Alone?","aliases":["kevin mccallister","mccalister","macallister"]},{"fact":"Buddy travels to New York City.","type":"choice","round":"Film and television","answer":"New York City","prompt":"In the film Elf, which city does Buddy travel to in search of his father?","options":["Chicago","Boston","New York City","Seattle"]},{"fact":"Olaf is the snowman in Frozen.","type":"choice","round":"Film and television","answer":"Frozen","prompt":"Which animated film features a snowman named Olaf?","options":["Tangled","Frozen","Moana","Encanto"]},{"fact":"206 bones versus 365 days.","type":"choice","round":"Higher or lower","answer":"Fewer","prompt":"Does an adult human typically have more or fewer bones than the number of days in a non-leap year?","options":["More","Fewer"]},{"fact":"A chessboard has 64 squares; a standard piano has 88 keys.","type":"choice","round":"Higher or lower","answer":"Lower","prompt":"Is the number of squares on a standard chessboard higher or lower than the number of keys on a standard piano?","options":["Higher","Lower"]},{"fact":"26 letters versus 118 named elements.","type":"choice","round":"Higher or lower","answer":"Lower","prompt":"Is the number of letters in the English alphabet higher or lower than the number of chemical elements in the periodic table?","options":["Higher","Lower"]},{"fact":"365 × 24 × 60 = 525,600.","type":"number","round":"Closest wins","answer":525600,"prompt":"How many minutes are there in a non-leap year?"},{"fact":"Toy Story was first released in 1995.","type":"number","round":"Closest wins","answer":1995,"prompt":"In what year did the first Toy Story film have its original cinema release?"},{"fact":"1 + 2 + 3 + 4 + 5 + 6 = 21.","type":"number","round":"Closest wins","answer":21,"prompt":"How many dots are there on all six faces of a standard six-sided die?"},{"fact":"A correct answer earns 100 points only if no other player gives it.","type":"unique","round":"Unique answers","answer":"Any month chosen by exactly one player","prompt":"Name one of the 12 months of the year. Only correct answers nobody else chooses score.","answer_map":{"may":100,"july":100,"june":100,"april":100,"march":100,"august":100,"january":100,"october":100,"december":100,"february":100,"november":100,"september":100}},{"fact":"Duplicates cancel each other out.","type":"unique","round":"Unique answers","answer":"Any of the 12 zodiac signs","prompt":"Name one of the 12 zodiac signs in Western astrology. Unique correct answers only.","answer_map":{"leo":100,"aries":100,"libra":100,"virgo":100,"cancer":100,"gemini":100,"pisces":100,"taurus":100,"scorpio":100,"aquarius":100,"capricorn":100,"sagittarius":100}},{"fact":"The weights are illustrative and fixed in advance, not derived from survey responses.","type":"ranked","round":"Rare answers","answer":"Afghanistan 50; Pakistan 50; Kazakhstan 75; Uzbekistan 100; Turkmenistan 100; Kyrgyzstan 100; Tajikistan 100","prompt":"Name a sovereign country with an English short name ending in -stan. Less obvious answers get more points under our fixed game ranking (not survey data).","answer_map":{"pakistan":50,"kazakhstan":75,"kyrgyzstan":100,"tajikistan":100,"uzbekistan":100,"afghanistan":50,"turkmenistan":100}},{"fact":"The emojis clue a boy left at home at Christmas.","type":"choice","round":"Emoji puzzles","answer":"Home Alone","prompt":"Which Christmas film is represented by 🏠 👦 🎄?","options":["Home Alone","The Polar Express","Elf","The Snowman"]},{"fact":"Lion plus crown.","type":"choice","round":"Emoji puzzles","answer":"The Lion King","prompt":"Which film title fits 🦁 👑?","options":["The Lion King","The Jungle Book","Madagascar","The Chronicles of Narnia"]},{"fact":"Sweden's flag has a yellow Nordic cross on a blue background.","type":"choice","media":"p01","round":"Picture round","answer":"Sweden","prompt":"Which country's national flag is shown?","options":["Norway","Sweden","Finland","Denmark"]},{"fact":"Japan's flag has a red disc on a white background.","type":"choice","media":"p02","round":"Picture round","answer":"Japan","prompt":"Which country's national flag is shown?","options":["Bangladesh","Japan","South Korea","Indonesia"]},{"fact":"Each valid unclaimed rank scores 100 points.","type":"draft","round":"Christmas Draft","answer":"Ace, 2–10, jack, queen, king","prompt":"Draft one of the 13 ranks from a standard 52-card deck. Each rank can be claimed only once.","answer_map":{"ace":100,"six":100,"ten":100,"two":100,"five":100,"four":100,"jack":100,"king":100,"nine":100,"eight":100,"queen":100,"seven":100,"three":100},"answer_aliases":{"2":"two","3":"three","4":"four","5":"five","6":"six","7":"seven","8":"eight","9":"nine","10":"ten","a":"ace","j":"jack","k":"king","q":"queen"}},{"fact":"Each valid unclaimed country scores 100 points.","type":"draft","round":"Christmas Draft","answer":"Examples: Mexico, Malta, Morocco, Mongolia, Malaysia and Mozambique","prompt":"Draft a sovereign country whose common English short name begins with M.","answer_map":{"mali":100,"malta":100,"malawi":100,"mexico":100,"monaco":100,"moldova":100,"morocco":100,"myanmar":100,"malaysia":100,"maldives":100,"mongolia":100,"mauritius":100,"madagascar":100,"mauritania":100,"micronesia":100,"montenegro":100,"mozambique":100,"marshallislands":100},"answer_aliases":{"federatedstatesofmicronesia":"micronesia"}},{"round":"Music round","type":"choice","prompt":"Listen to the melody. Which Christmas song is it?","media":"a01","options":["Jingle Bells","Deck the Halls","Silent Night","We Wish You a Merry Christmas"],"answer":"Jingle Bells","fact":"The melody is from the song published by James Lord Pierpont in 1857. This clip is newly synthesised, not a commercial recording."},{"round":"Music round","type":"text","prompt":"Name the Christmas carol played in this melody.","media":"a02","answer":"Silent Night","aliases":["stille nacht","silent night holy night"],"fact":"The carol was first performed in 1818. This clip is a newly synthesised melody."},{"round":"Family Fortunes practice","type":"survey","prompt":"Name something people might serve with a Christmas dinner. The practice board uses fictional example responses, not an actual survey.","answer":"Practice board: roast potatoes 35, turkey 25, gravy 15, stuffing 10, Brussels sprouts 8, pigs in blankets 7","survey_n":100,"survey_demo":true,"survey_counts":{"roastpotatoes":35,"turkey":25,"gravy":15,"stuffing":10,"brusselssprouts":8,"pigsinblankets":7},"answer_aliases":{"roasties":"roastpotatoes","roastpotato":"roastpotatoes","sprouts":"brusselssprouts","brussels":"brusselssprouts","pigsinblanket":"pigsinblankets"},"fact":"Fictional 100-response practice board. One guess per player; the percentage of responses is the point score. Final boards require real survey data."}]$pack$::jsonb);
CREATE OR REPLACE FUNCTION public.christmas_quiz_action(p_action text, p_data jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
 r quiz_private.rooms%rowtype; room_code text; t text; name text; a text; q jsonb; k text; v jsonb; best numeric; delta numeric; award int; tm timestamptz; outj jsonb; num int; tries int; n int; mode_in text; secs int; pack_id text; eligible_count int; top_score int; top_tokens jsonb; first_round boolean; normal text; remaining int; draft_active text; player_count int; raw_answer text; draft_claims jsonb;
begin
 if p_action not in ('create','join','state','start','continue','answer','pause','resume','joker') or jsonb_typeof(p_data) is distinct from 'object' then raise exception 'Invalid action'; end if;
 tm:=clock_timestamp();
 if p_action='create' then
   pack_id:=coalesce(p_data->>'pack','demo-v1'); if pack_id not in ('demo-v1','demo-v2','demo-v3','demo-v4') then raise exception 'Unknown quiz pack'; end if; mode_in:=coalesce(p_data->>'mode','individual'); secs:=coalesce((p_data->>'seconds')::int,30);
   if mode_in not in ('individual','team') or secs not in (20,30,45,60) then raise exception 'Invalid settings'; end if;
   -- Bound room creation and lifetime. Anonymous room creation is intentionally public through the gateway.
   perform pg_advisory_xact_lock(912251226);
   delete from quiz_private.rooms where created_at < tm-interval '24 hours';
   if (select count(*) from quiz_private.rooms where created_at > tm-interval '1 hour')>=30 then raise exception 'Room creation limit reached'; end if;
   t:=replace(gen_random_uuid()::text,'-','')||replace(gen_random_uuid()::text,'-','');
   for tries in 1..20 loop
      room_code:=(100000+floor(random()*900000))::int::text;
      insert into quiz_private.rooms(code,host,mode,seconds,questions,advanced) select room_code,t,mode_in,secs,questions,pack_id<>'demo-v1' from quiz_private.packs where id=pack_id on conflict do nothing;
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
 if p_action in ('start','continue','pause','resume') and t<>r.host then raise exception 'Host only'; end if;
 n:=jsonb_array_length(r.questions);
 if p_action='pause' then
   if r.phase not in ('question','reveal') or tm>=r.deadline then raise exception 'Cannot pause now'; end if;
   r.paused_phase:=r.phase;r.paused_seconds:=greatest(1,ceil(extract(epoch from r.deadline-tm))::int);r.phase:='paused';r.deadline:=null;
 elsif p_action='resume' then
   if r.phase<>'paused' then raise exception 'Game is not paused';end if;
   r.phase:=r.paused_phase;r.deadline:=tm+make_interval(secs=>r.paused_seconds);r.paused_phase:=null;r.paused_seconds:=null;
 end if;
 -- Transition after reveal; one transaction locks the room throughout.
 if r.phase='reveal' and tm>=r.deadline then
   if r.idx>=n then
      select max((e.value->>'score')::int) into top_score from jsonb_each(r.players)e;
      select coalesce(jsonb_agg(e.key),'[]') into top_tokens from jsonb_each(r.players)e where (e.value->>'score')::int=top_score;
      if r.advanced and r.tie_tokens='[]' and jsonb_array_length(top_tokens)>1 then
        r.tie_tokens:=top_tokens;r.questions:=r.questions||jsonb_build_array(jsonb_build_object('round','Tiebreaker','type','number','prompt','How many seconds are in exactly one week?','answer',604800,'fact','7 × 24 × 60 × 60 = 604,800.','tiebreaker',true));n:=n+1;r.phase:='break';r.deadline:=null;
      else r.phase:='finished';r.deadline:=null;end if;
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
  if not r.advanced or not (r.players ? t) or r.phase<>'question' or tm>=r.deadline or not first_round or (r.answers ? t) or (r.players->t ? 'joker_round') or coalesce((q->>'tiebreaker')::boolean,false) or (p_data->>'number')::int is distinct from r.idx then raise exception 'Joker unavailable';end if;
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
   r.phase:='reveal';r.deadline:=tm+interval '8 seconds';
 end if;
 update quiz_private.rooms x set phase=r.phase,idx=r.idx,deadline=r.deadline,players=r.players,answers=r.answers,awards=r.awards,questions=r.questions,tie_tokens=r.tie_tokens,paused_phase=r.paused_phase,paused_seconds=r.paused_seconds,draft_idx=r.draft_idx,draft_order=r.draft_order,draft_pos=r.draft_pos,draft_display=r.draft_display where x.code=r.code;
 outj:=jsonb_build_object('code',r.code,'mode',r.mode,'phase',r.phase,'number',r.idx,'total',n,'remaining',greatest(0,ceil(extract(epoch from r.deadline-clock_timestamp()))),'host',t=r.host,'players',coalesce((select jsonb_agg(e.value-'joker_round' order by (e.value->>'score')::int desc,e.value->>'name') from jsonb_each(r.players)e),'[]'),'submitted',(select count(*) from jsonb_each(r.answers)),'joined',r.players ? t,'locked',r.answers ? t,'my_name',r.players->t->>'name','my_score',coalesce((r.players->t->>'score')::int,0));
 outj:=outj||jsonb_build_object('advanced',r.advanced,'paused_seconds',r.paused_seconds,'eligible_count',eligible_count,'can_answer',(r.players ? t) and (not coalesce((q->>'tiebreaker')::boolean,false) or r.tie_tokens ? t) and (coalesce(q->>'type','')<>'draft' or t is not distinct from draft_active),'joker_round',r.players->t->>'joker_round','can_joker',coalesce(r.advanced and (r.players ? t) and r.phase='question' and first_round and not (r.answers ? t) and not (r.players->t ? 'joker_round') and not coalesce((q->>'tiebreaker')::boolean,false),false));
 if r.phase in ('question','reveal','break') then outj:=outj||jsonb_build_object('question',jsonb_strip_nulls(jsonb_build_object('round',q->'round','type',q->'type','prompt',q->'prompt','options',q->'options','media',q->'media','tiebreaker',q->'tiebreaker','survey_n',q->'survey_n','survey_demo',q->'survey_demo'))); end if;
 if q->>'type'='draft' and r.phase in ('question','reveal','break') then
  select coalesce(jsonb_agg(jsonb_build_object('name',r.players->(e.value)->>'name','answer',r.draft_display->>e.value,'skipped',coalesce(r.answers->>e.value,'')='','award',case when r.phase in ('reveal','break') then (r.awards->>e.value)::int else null end) order by e.ord),'[]') into draft_claims from jsonb_array_elements_text(r.draft_order) with ordinality e(value,ord) where r.answers ? e.value;
  outj:=outj||jsonb_build_object('draft_turn',case when r.phase='question' then r.players->draft_active->>'name' else null end,'draft_claims',draft_claims);
 end if;
 if r.phase in ('reveal','break') then outj:=outj||jsonb_build_object('answer',q->'answer','fact',q->>'fact','my_award',coalesce((r.awards->>t)::int,0)); end if;
 return outj;
end $function$
;
revoke all on function public.christmas_quiz_action(text,jsonb) from public, anon, authenticated;
grant execute on function public.christmas_quiz_action(text,jsonb) to service_role;
