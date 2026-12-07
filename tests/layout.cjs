const { chromium } = require('playwright');
const assert = require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--no-sandbox']});
 const errors=[];
 try{
  for(const [width,height] of [[1920,1080],[1280,720],[390,844],[320,568]]){
   const page=await browser.newPage({viewport:{width,height},reducedMotion:'reduce'});
   page.on('pageerror',e=>errors.push(e.message));const requests=[];
   await page.route('**/functions/v1/christmas-quiz',route=>{requests.push(route.request().url());return route.abort()});
   await page.goto('http://127.0.0.1:8090/?preview=1');await page.locator('#preview-next').waitFor();
   const verify=async(label,host)=>{
    const m=await page.evaluate(()=>{
     const panel=document.querySelector('#screen'),rect=e=>e?.getBoundingClientRect(),p=rect(panel),heading=rect(document.querySelector('.question-title')),timer=rect(document.querySelector('.timer-unit')),digits=rect(document.querySelector('#timer')),option=[...document.querySelectorAll('.option-card')].map(e=>{const a=rect(e),b=rect(e.querySelector('.option-text'));return Math.abs((a.left+a.width/2)-(b.left+b.width/2))});return {overflow:document.documentElement.scrollWidth-innerWidth,phase:panel.className,headingError:heading?Math.abs(heading.left+heading.width/2-p.left-p.width/2):0,timerError:timer&&digits?Math.abs(timer.left+timer.width/2-digits.left-digits.width/2):0,ratio:timer?timer.width/timer.height:1,options:option,panelBottom:p.bottom,viewport:innerHeight,stageText:panel.innerText.slice(0,130)}});
    assert(m.overflow<=1,label+' horizontal overflow '+m.overflow);
    assert(m.headingError<2,label+' question heading off centre '+m.headingError);
    assert(m.timerError<2,label+' timer digits off centre '+m.timerError);
    assert(Math.abs(m.ratio-1)<.02,label+' timer not circular');
    assert(m.options.every(x=>x<2),label+' answer labels off centre '+m.options);
    if(host&&width>=1280&&!m.phase.includes('phase-finished'))assert(m.panelBottom<=height+8,label+' TV stage exceeds viewport: '+m.panelBottom+' > '+height);
    console.log(label,JSON.stringify(m));
   };
   const host=true;for(let i=0;i<8;i++){await verify(width+'x'+height+' TV '+i,host);if(i<7)await page.locator('#preview-next').click()}
   await page.locator('#preview-device').click();for(let i=0;i<8;i++){await verify(width+'x'+height+' phone '+i,false);if(i<7)await page.locator('#preview-next').click()}
   assert.equal(requests.length,0,'preview sent network game requests');
   await page.goto('http://127.0.0.1:8090/');await page.locator('#create').waitFor();assert.equal(await page.locator('#screen').count(),1);assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'home overflows');
   await page.locator('#pack').selectOption('private');assert.equal(await page.locator('#seconds').inputValue(),'30');assert.equal(await page.locator('#reveal-seconds').inputValue(),'12');assert.equal(await page.locator('#joker-enabled').isChecked(),false);assert(await page.locator('#pack-code').isVisible());
   await page.close()
  }
  assert.deepEqual(errors,[],'browser errors');console.log('PASS: four viewports, 64 preview screens, zero game network requests, alignment, responsive layout and setup.');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});