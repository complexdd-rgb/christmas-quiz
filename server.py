"""Local-only Christmas Quiz server. Python 3.10+, no dependencies."""
import json, time, secrets, threading, socket, re, unicodedata, math, os
from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs
BASE=Path(__file__).resolve().parent
QUESTIONS=json.loads((BASE/'questions.json').read_text(encoding='utf-8'))
ROOMS={}; LOCK=threading.RLock()

def norm(x):
    return ''.join(c for c in unicodedata.normalize('NFKD',str(x).casefold()) if c.isalnum())
def token(): return secrets.token_urlsafe(24)
def now(): return time.time()
def advance(r):
    r['index']+=1; r['answers']={}; r['awards']={}
    if r['index']>=len(QUESTIONS): r['phase']='finished'; r['deadline']=0
    else: r['phase']='question'; r['deadline']=now()+r['seconds']
def score(r):
    q=QUESTIONS[r['index']]; answers=r['answers']; awards={k:0 for k in r['players']}
    if q['type']=='number' and answers:
        best=min(abs(float(v)-q['answer']) for v in answers.values())
        for k,v in answers.items(): awards[k]=100 if abs(float(v)-q['answer'])==best else 0
    elif q['type']!='number':
        accepted={norm(q['answer']),*(norm(a) for a in q.get('aliases',[]))}
        for k,v in answers.items(): awards[k]=100 if norm(v) in accepted else 0
    for k,v in awards.items(): r['players'][k]['score']+=v
    r['awards']=awards; r['phase']='reveal'; r['deadline']=now()+r['reveal_seconds']
def tick(r):
    if r['phase']=='question' and (now()>=r['deadline'] or (r['players'] and len(r['answers'])==len(r['players']))): score(r)
    elif r['phase']=='reveal' and now()>=r['deadline']:
        i=r['index']; boundary=i+1<len(QUESTIONS) and QUESTIONS[i+1]['round']!=QUESTIONS[i]['round']
        if boundary: r['phase']='break'; r['deadline']=0
        else: advance(r)
def state(r,t):
    tick(r); phase=r['phase']; i=r['index']; q=QUESTIONS[i] if 0<=i<len(QUESTIONS) else None
    out={'code':r['code'],'mode':r['mode'],'phase':phase,'number':min(i+1,len(QUESTIONS)),'total':len(QUESTIONS),'remaining':max(0,math.ceil(r['deadline']-now())),'host':t==r['host'],'players':sorted([{'name':p['name'],'score':p['score']} for p in r['players'].values()],key=lambda p:-p['score']),'submitted':len(r['answers']),'joined':t in r['players'],'locked':t in r['answers'],'my_name':r['players'].get(t,{}).get('name'),'my_score':r['players'].get(t,{}).get('score',0)}
    if q and phase in ('question','reveal','break'):
        out['question']={k:v for k,v in q.items() if k in ('round','type','prompt','options')}
        if phase in ('reveal','break'):
            out.update(answer=q['answer'],fact=q.get('fact',''),my_award=r['awards'].get(t,0))
    return out
class Handler(BaseHTTPRequestHandler):
    def log_message(self,*args): pass
    def send_json(self,data,status=200):
        b=json.dumps(data).encode(); self.send_response(status); self.send_header('Content-Type','application/json'); self.send_header('Cache-Control','no-store'); self.send_header('Content-Length',str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_GET(self):
        u=urlparse(self.path)
        if u.path=='/api/state':
            p=parse_qs(u.query); code=p.get('code',[''])[0]; t=p.get('token',[''])[0]
            with LOCK:
                r=ROOMS.get(code)
                if not r or (t!=r['host'] and t not in r['players']): return self.send_json({'error':'Room or session not found.'},404)
                return self.send_json(state(r,t))
        files={'/':('index.html','text/html'),'/app.js':('app.js','text/javascript'),'/style.css':('style.css','text/css')}
        if u.path not in files: return self.send_error(404)
        file,mime=files[u.path]; b=(BASE/'web'/file).read_bytes(); self.send_response(200); self.send_header('Content-Type',mime+'; charset=utf-8'); self.send_header('Content-Length',str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_POST(self):
        try:
            n=int(self.headers.get('Content-Length','0'))
            if not 0<n<=8192: raise ValueError('Invalid request.')
            d=json.loads(self.rfile.read(n)); assert isinstance(d,dict)
            with LOCK: result=self.action(self.path,d)
            self.send_json(result)
        except (ValueError,KeyError,TypeError,AssertionError) as e: self.send_json({'error':str(e) or 'Invalid request.'},400)
    def action(self,path,d):
        if path=='/api/create':
            code=''.join(secrets.choice('23456789') for _ in range(6))
            while code in ROOMS: code=''.join(secrets.choice('23456789') for _ in range(6))
            mode=d.get('mode','individual'); seconds=int(d.get('seconds',30))
            if mode not in ('individual','team') or seconds not in (20,30,45,60): raise ValueError('Invalid settings.')
            t=token(); ROOMS[code]={'code':code,'host':t,'mode':mode,'seconds':seconds,'reveal_seconds':8,'phase':'lobby','index':-1,'deadline':0,'players':{},'answers':{},'awards':{}}
            return {'code':code,'token':t}
        code=str(d.get('code','')); r=ROOMS.get(code)
        if not r: raise ValueError('Room not found.')
        tick(r)
        if path=='/api/join':
            name=str(d.get('name','')).strip()
            if r['phase']!='lobby': raise ValueError('Game already started. Reopen your original device to reconnect.')
            if not 1<=len(name)<=30: raise ValueError('Enter a name up to 30 characters.')
            if len(r['players'])>=12: raise ValueError('Room is full.')
            if any(p['name'].casefold()==name.casefold() for p in r['players'].values()): raise ValueError('That name is already in use.')
            t=token(); r['players'][t]={'name':name,'score':0}; return {'code':code,'token':t}
        t=d.get('token','')
        if path=='/api/answer':
            if t not in r['players'] or r['phase']!='question' or d.get('number')!=r['index']+1: raise ValueError('Answer window closed.')
            if t in r['answers']: raise ValueError('Answer already locked.')
            q=QUESTIONS[r['index']]; a=str(d.get('answer','')).strip()
            if not a or len(a)>160: raise ValueError('Enter an answer.')
            if q['type']=='choice' and a not in q['options']: raise ValueError('Choose a listed answer.')
            if q['type']=='number':
                a=float(a.replace(',',''))
                if not math.isfinite(a) or abs(a)>1e18: raise ValueError('Enter a finite number.')
            r['answers'][t]=a; return state(r,t)
        if t!=r['host']: raise ValueError('Host only.')
        if path=='/api/start' and r['phase']=='lobby':
            if not r['players']: raise ValueError('Wait for at least one player.')
            advance(r)
        elif path=='/api/continue' and r['phase']=='break': advance(r)
        else: raise ValueError('Action unavailable.')
        return state(r,t)
def local_ip():
    try:
        with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as s:
            s.connect(('192.0.2.1',80)); return s.getsockname()[0]
    except OSError: return '127.0.0.1'
if __name__=='__main__':
    port=int(os.environ.get('PORT','8765')); print(f'Host: http://localhost:{port}\nPhones: http://{local_ip()}:{port}\nKeep this window open. Ctrl+C to stop.',flush=True)
    ThreadingHTTPServer(('0.0.0.0',port),Handler).serve_forever()
