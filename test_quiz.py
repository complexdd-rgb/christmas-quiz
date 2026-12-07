import unittest, server
from unittest.mock import patch
from urllib.request import urlopen, Request
from urllib.error import HTTPError
import json, threading
class QuizTest(unittest.TestCase):
    def test_full_game(self):
        server.ROOMS.clear()
        http=server.ThreadingHTTPServer(('127.0.0.1',0),server.Handler)
        thread=threading.Thread(target=http.serve_forever,daemon=True);thread.start()
        base=f'http://127.0.0.1:{http.server_port}'
        def post(path, data):
            with urlopen(Request(base+'/api/'+path,data=json.dumps(data).encode(),headers={'Content-Type':'application/json'})) as r:return json.load(r)
        def get(s):
            with urlopen(base+'/api/state?code='+s['code']+'&token='+s['token']) as r:return json.load(r)
        try:
            host=post('create',{'mode':'team','seconds':20});code=host['code']
            players=[post('join',{'code':code,'name':f'Team {i}'}) for i in range(10)]
            self.assertEqual(len(get(host)['players']),10)
            self.assertEqual(urlopen(base+'/').status,200)
            with self.assertRaises(HTTPError):urlopen(base+'/questions.json')
            with self.assertRaises(HTTPError):post('start',players[0])
            post('start',host)
            with self.assertRaises(HTTPError):post('join',{'code':code,'name':'late'})
            for i,q in enumerate(server.QUESTIONS):
                s=get(host);self.assertEqual(s['number'],i+1);self.assertNotIn('answer',s);self.assertNotIn('fact',s['question']);self.assertEqual(s['phase'],'question')
                for j,p in enumerate(players):
                    a=q['answer'] if j==0 else (q['answer']+j if q['type']=='number' else (next(o for o in q['options'] if o!=q['answer']) if q['type']=='choice' else 'wrong'))
                    post('answer',{**p,'number':i+1,'answer':a})
                    if j==0:
                        with self.assertRaises(HTTPError):post('answer',{**p,'number':i+1,'answer':a})
                s=get(players[0]);self.assertEqual(s['phase'],'reveal');self.assertEqual(s['answer'],q['answer']);self.assertEqual(s['my_score'],100*(i+1));self.assertEqual(get(players[1])['my_score'],0)
                server.ROOMS[code]['deadline']=0
                s=get(host)
                if s['phase']=='break':post('continue',host)
            self.assertEqual(get(host)['phase'],'finished');self.assertEqual(get(host)['players'][0]['score'],1500)
            self.assertEqual(get(players[0])['my_score'],1500)
            # Deadline path with no submissions, individual mode
            host2=post('create',{'mode':'individual','seconds':20});p=post('join',{'code':host2['code'],'name':'Solo'});post('start',host2);server.ROOMS[host2['code']]['deadline']=0
            self.assertEqual(get(p)['phase'],'reveal');self.assertEqual(get(p)['my_score'],0)
        finally:http.shutdown();http.server_close()
if __name__=='__main__':unittest.main()
