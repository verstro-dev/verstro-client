require 'yaml'
require 'json'
require 'digest'
SOURCE='/Users/raymond/Library/Application Support/com.verstro.rel002.tuntest/config.yaml'
EXPECTED='9041f8da8eccd2f41f138ed0fc183654a38d69ceadfa8b68e5e0eb7feadde79c'
def selected(raw)
 raise 'source_changed' unless Digest::SHA256.hexdigest(raw)==EXPECTED
 d=YAML.safe_load(raw, [], [], false);raise 'mapping' unless d.is_a?(Hash)
 rows=d.fetch('proxies',[]).select{|v|v.is_a?(Hash)&&v['server']=='168.144.45.134'&&v['type']=='vless'&&v['port']==8443}
 raise 'unique' unless rows.size==1
 v=rows[0];raise 'policy' unless v['name']=='sgp-1-reality'&&v['tls']==true&&v['skip-cert-verify']!=true&&v['network']=='tcp'&&v['flow']=='xtls-rprx-vision'&&v['uuid'].to_s.match(/\A[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\z/)
 r=v['reality-opts'];raise 'reality' unless r.is_a?(Hash)&&r['public-key'].is_a?(String)&&r['public-key'].size.between?(40,48)
 keys=['name','type','server','port','uuid','flow','network','tls','servername','client-fingerprint','reality-opts']
 out=v.select{|k,x|keys.include?(k)};out['name']='ONLY_APPROVED_SG';out['udp']=false;out['skip-cert-verify']=false
 raise 'hybrid_type' if r.key?('support-x25519mlkem768')&&! [true,false].include?(r['support-x25519mlkem768'])
 out['reality-opts']=r.select{|k,x|['public-key','short-id','support-x25519mlkem768'].include?(k)}
 out
end
if __FILE__==$0
 begin
  s=File.lstat(SOURCE);raise 'source_identity' unless s.file?&&!s.symlink?&&s.uid==Process.uid&&s.size<=1048576
  raw=File.binread(SOURCE);v=selected(raw);after=File.lstat(SOURCE);raise 'source_changed' unless [after.dev,after.ino,after.size,after.mtime,after.ctime,after.mode]==[s.dev,s.ino,s.size,s.mtime,s.ctime,s.mode]
  STDOUT.write(JSON.generate(v)) # caller uses PIPE; never invoke to a terminal or log
 rescue Exception
  STDERR.write('source_rejected');exit 2
 end
end
