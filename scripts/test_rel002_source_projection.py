import hashlib,json,subprocess,unittest
from pathlib import Path
SOURCE=(Path(__file__).parent/'rel002_source_projection.rb').read_text()
NODE=dict(name='sgp-1-reality',type='vless',server='168.144.45.134',port=8443,tls=True,network='tcp',flow='xtls-rprx-vision',uuid='00000000-0000-4000-8000-000000000001',**{'reality-opts':{'public-key':'A'*43,'short-id':'12'},'skip-cert-verify':False,'password':'synthetic_not_exported'})
class Tests(unittest.TestCase):
 def select(self,rows,wrong_hash=False):
  raw=json.dumps({'proxies':rows});expected=hashlib.sha256(raw.encode()).hexdigest()
  code=SOURCE.replace("EXPECTED='9041f8da8eccd2f41f138ed0fc183654a38d69ceadfa8b68e5e0eb7feadde79c'","EXPECTED='"+('0'*64 if wrong_hash else expected)+"'")
  wrapper="require 'json'; eval(JSON.parse(STDIN.read),TOPLEVEL_BINDING,'fixture.rb'); begin; puts JSON.generate(selected("+json.dumps(raw)+")); rescue Exception; STDERR.write('source_rejected'); exit 2; end"
  return subprocess.run(['/usr/bin/ruby','--disable-gems','-e',wrapper],input=json.dumps(code),text=True,capture_output=True,timeout=3)
 def test_only_selected_synthetic_node_exported(self):
  r=self.select([NODE]);self.assertEqual(r.returncode,0,r.stderr);v=json.loads(r.stdout);self.assertEqual(v['server'],'168.144.45.134');self.assertEqual(v['name'],'ONLY_APPROVED_SG');self.assertNotIn('password',v);self.assertFalse(v['skip-cert-verify'])
 def test_hybrid_capability_is_preserved_not_dropped_or_invented(self):
  for flag in (True,False,None):
   opts=dict(NODE['reality-opts'])
   if flag is not None:opts['support-x25519mlkem768']=flag
   node=dict(NODE,**{'reality-opts':opts})
   result=self.select([node]);self.assertEqual(result.returncode,0,result.stderr)
   projected=json.loads(result.stdout)['reality-opts']
   self.assertEqual('support-x25519mlkem768' in projected,flag is not None)
   if flag is not None:self.assertIs(projected['support-x25519mlkem768'],flag)
 def test_invalid_hybrid_capability_is_rejected_without_raw_output(self):
  for flag in ('true',1,{},None):
   node=dict(NODE,**{'reality-opts':dict(NODE['reality-opts'],**{'support-x25519mlkem768':flag})})
   result=self.select([node]);self.assertEqual(result.returncode,2)
   self.assertEqual(result.stdout,'');self.assertEqual(result.stderr,'source_rejected')
 def test_changed_hash_duplicates_wrong_TLS_rejected_without_raw_output(self):
  for rows,wrong in [([NODE],True),([NODE,NODE],False),([dict(NODE,**{'skip-cert-verify':True})],False)]:
   r=self.select(rows,wrong);self.assertEqual(r.returncode,2);self.assertEqual(r.stdout,'');self.assertEqual(r.stderr,'source_rejected')
if __name__=='__main__':unittest.main(verbosity=2)
