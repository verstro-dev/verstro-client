import unittest,json
from rel002_android_diagnostic_reader import validate,argv,PREFIX
ROW={'target':'www.cloudflare.com','transport':'tcp','route':'us-buyvm-1-reality','phase':'route','result':'route_observed'}
def line(row=ROW):return PREFIX+json.dumps(row,separators=(',',':'))
class FilterTests(unittest.TestCase):
 def test_first_IO_is_exact_stage_not_TLS_success(self):
  for phase in ('first_read','first_write'):
   row=dict(ROW,route='sgp-1-reality',phase=phase,result='returned')
   self.assertEqual(validate(line(row)),[row])
   self.assertEqual(validate(line(dict(row,result='entered'))),[dict(row,result='entered')])
   for change in [dict(route='unknown'),dict(transport='udp'),dict(result='tls_success')]:
    with self.assertRaises(ValueError):validate(line(dict(row,**change)))
 def test_exact_private_vless_stage_schema(self):
  row=dict(ROW,phase='tcp_connect',result='timeout')
  self.assertEqual(validate(line(row)),[row])
  row=dict(ROW,phase='stream_setup',result='returned')
  self.assertEqual(validate(line(row)),[row])
  for changes in [dict(transport='udp'),dict(route='unknown'),dict(route='us-buyvm-1-ss'),dict(result='tls_success'),dict(target=None)]:
   with self.assertRaises(ValueError):validate(line(dict(row,**changes)))
 def test_entered_is_only_first_IO(self):
  for phase in ('tcp_connect','stream_setup','route','dial'):
   with self.assertRaises(ValueError):validate(line(dict(ROW,phase=phase,result='entered')))
 def test_valid(self):self.assertEqual(validate(line()+'\n'),[ROW])
 def test_no_empty_or_raw(self):
  for s in ['', 'private-secret', 'other '+line(), line()+'\nprivate-secret', 'x'*8193]:
   with self.assertRaises((ValueError,TypeError)):validate(s)
 def test_no_sensitive_fields(self):
  for row in [dict(ROW,token='private-secret'),dict(ROW,route='private-secret'),dict(ROW,target='evil.test'),dict(ROW,result='tls_success'),dict(ROW,route=['private-secret'])]:
   with self.assertRaises((ValueError,TypeError)):validate(line(row))
 def test_enum_combinations(self):
  self.assertEqual(validate(line(dict(ROW,target=None,transport='unknown',route='unknown',phase='tun',result='interface_lost')))[0]['result'],'interface_lost')
  for row in [dict(ROW,phase='tun'),dict(ROW,phase='dial'),dict(ROW,target=None),dict(ROW,transport='unknown')]:
   with self.assertRaises(ValueError):validate(line(row))
 def test_duplicate_key(self):
  with self.assertRaises(ValueError):validate(PREFIX+'{"target":"www.cloudflare.com","target":"evil.test"}')
 def test_cap(self):
  self.assertEqual(len(validate('\n'.join([line()]*16))),16)
  with self.assertRaises(ValueError):validate('\n'.join([line()]*17))
 def test_command_target(self):
  a=argv('test-device','1234','10-22 12:34:56.789');self.assertEqual(a[1:4],['-s','test-device','shell']);self.assertIn('--pid=1234',a[4]);self.assertIn("'^VERSTRO_REL002_DIAG",a[4]);self.assertIn('head -n 17',a[4])
 def test_no_shell_injection(self):
  for pid,since in [('123;id','10-22 12:34:56.789'),('123','x\nprivate-secret'),('0','10-22 12:34:56.789')]:
   with self.assertRaises(ValueError):argv('test-device',pid,since)
if __name__=='__main__':unittest.main(verbosity=2)
