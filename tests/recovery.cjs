const { chromium }=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--no-sandbox']});
 try{
  const page=await browser.newPage({viewport:{width:390,height:844},reducedMotion:'reduce'});
  const errors=[];page.on('pageerror',e=>errors.push(e.message));page.on('dialog',d=>d.accept());
  const token='a'.repeat(64),session={code:'246810',token,role:'player',name:'Rehearsal'};
  await page.addInitScript(s=>{sessionStorage.setItem('christmas-cloud-session',JSON.stringify(s));localStorage.setItem('christmas-recovery-v1',JSON.stringify([{...s,savedAt:Date.now()}]))},session);
  let locked=false,fail=false,answerStarted=false,releaseAnswer;
  const gate=new Promise(r=>releaseAnswer=r),base={code:session.code,mode:'individual',phase:'question',number:1,total:3,remaining:30,host:false,joined:true,players:[{name:'Rehearsal',score:0}],my_name:'Rehearsal',my_score:0,question:{round:'Rehearsal',type:'choice',prompt:'Sample question?',options:['One','Two']},round_number:1,round_count:1,seconds:30,reveal_seconds:12,can_answer:true,eligible_count:1,joker_enabled:false,tiebreak_enabled:false};
  await page.route('**/functions/v1/christmas-quiz',async route=>{
   const req=route.request(),headers={'access-control-allow-origin':'*','access-control-allow-methods':'POST, OPTIONS','access-control-allow-headers':'content-type','content-type':'application/json'};
   if(req.method()==='OPTIONS')return route.fulfill({status:204,headers});
   const body=req.postDataJSON();
   assert.equal(body.data.token,token);
   if(body.action==='answer'){locked=true;answerStarted=true;await gate;}
   else if(body.action==='state'&&fail){fail=false;return route.abort('internetdisconnected')}
   return route.fulfill({status:200,headers,body:JSON.stringify({...base,locked,submitted:locked?1:0})});
  });
  await page.goto('http://127.0.0.1:8090/');
  await page.locator('[data-choice="0"]').waitFor();
  await page.locator('[data-choice="0"]').click();
  await page.waitForFunction(()=>true); // pending request is controlled by the route
  for(let i=0;!answerStarted&&i<40;i++)await new Promise(r=>setTimeout(r,50));
  assert(answerStarted,'answer request never started');
  await page.locator('#leave').click();
  await page.locator('#create').waitFor();
  releaseAnswer();await page.waitForTimeout(400);
  assert(await page.locator('#create').isVisible(),'late answer reopened a departed room');
  assert.equal(await page.locator('.lock-card').count(),0);
  await page.locator('[data-resume="0"]').click();
  await page.locator('.lock-card').waitFor();
  assert((await page.locator('.lock-card').innerText()).includes('Answer locked'),'recovered answer was lost');
  fail=true;
  await page.locator('#connection[data-state="Reconnecting"]').waitFor({timeout:8000});
  await page.locator('#connection[data-state="Connected"]').waitFor({timeout:8000});
  assert(await page.locator('.lock-card').isVisible(),'reconnect lost answer lock');
  assert.deepEqual(errors,[]);
  console.log('PASS: delayed answer after leave, saved-session recovery, interrupted poll and reconnect; no live backend requests.');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});