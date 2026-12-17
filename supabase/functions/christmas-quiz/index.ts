import postgres from "npm:postgres@3.4.7";
let db: ReturnType<typeof postgres> | undefined;
async function directAction(action:string,data:Record<string,unknown>){
 const connection=Deno.env.get("SUPABASE_DB_URL");
 if(!connection)throw new Error("Database connection unavailable");
 db??=postgres(connection,{prepare:false,max:1,connect_timeout:5,idle_timeout:10,ssl:"verify-full"});
 return await db.begin(async tx=>{
  await tx`set local role service_role`;
  await tx`set local statement_timeout = '5s'`;
  // Bind the serialized request as text first, then parse exactly once in Postgres.
  // Binding it directly as jsonb can double-encode an already serialized JSON string.
  const rows=await tx`select public.christmas_quiz_action(${action}::text,${JSON.stringify(data)}::text::jsonb) as result`;
  return rows[0].result;
 });
}
// Public join/create; every other action requires a high-entropy room capability.
const headers={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"content-type, apikey, authorization","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json","Cache-Control":"no-store","X-Content-Type-Options":"nosniff"};
const respond=(data:unknown,status=200)=>new Response(JSON.stringify(data),{status,headers});
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response(null,{status:204,headers});
 if(req.method!=="POST")return respond({error:"POST required"},405);
 try{
  const raw=await req.text(); if(raw.length>8192)return respond({error:"Request too large"},413);
  const body=JSON.parse(raw);const action=body?.action;const data=body?.data;
  if(!["create","join","state","start","continue","answer","pause","resume","joker","remove","adjust"].includes(action)||!data||typeof data!=="object"||Array.isArray(data))return respond({error:"Invalid request"},400);
  if(action!=="create"&&!/^\d{6}$/.test(String(data.code??"")))return respond({error:"Invalid room code"},400);
  if(!["create","join"].includes(action)&&! /^[a-f0-9]{64}$/.test(String(data.token??"")))return respond({error:"Room or session not found"},404);
  const url=Deno.env.get("SUPABASE_URL"), key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if(!url||!key)return respond({error:"Backend unavailable"},503);
  const r=await fetch(url+"/rest/v1/rpc/christmas_quiz_action",{method:"POST",headers:{"Content-Type":"application/json","apikey":key,"Authorization":"Bearer "+key},body:JSON.stringify({p_action:action,p_data:data})});
  // A 526 gateway certificate rejection occurs before the RPC is executed.
  // Do not retry ambiguous timeouts or other upstream failures: actions may have committed.
  if(r.status===526){
   console.warn("Quiz API gateway certificate failure; attempting direct database connection");
   try{const result=await directAction(action,data);return respond(result);}
   catch(e){const err=e as {code?:string,message?:string};if(err.code==="P0001"){const message=String(err.message);return respond({error:message},message==="Room or session not found"?404:400);}
    console.error("Quiz direct database unavailable",err.code??(e instanceof Error?e.name:"unknown"));
    return respond({error:"Quiz database connection unavailable. Please try again shortly."},503);
   }
  }
  let result;
  try{result=await r.json()}catch{console.error("Quiz gateway returned non-JSON",r.status);return respond({error:"Quiz service temporarily unavailable. Please try again shortly."},503);}
  if(!r.ok){
   if(result.code==="P0001"){const message=String(result.message);return respond({error:message},message==="Room or session not found"?404:400);}
   console.error("Quiz RPC error",result.code);return respond({error:"Game service unavailable"},503);
  }
  return respond(result);
 }catch(e){console.error("Quiz request failed",e instanceof Error?e.name:"unknown");return respond({error:e instanceof SyntaxError?"Invalid request":"Quiz service temporarily unavailable. Please try again shortly."},e instanceof SyntaxError?400:503);}
});
