"""Bounded REL-002 Android diagnostic reader. Never exports raw stderr/logs."""
import argparse, json, re, subprocess, sys, shlex
PREFIX='VERSTRO_REL002_DIAG '
ROUTES={'unknown','us-buyvm-1-reality','us-buyvm-1-ss','sgp-1-reality','sgp-1-ss','direct','reject'}
ERRORS={'timeout','eof','reset','closed','refused','unsupported','error'}
def validate(data):
    if len(data)>8192: raise ValueError('output size')
    lines=data.splitlines()
    if not lines or len(lines)>16: raise ValueError('record count')
    records=[]
    for line in lines:
        if not line.startswith(PREFIX) or len(line)>512: raise ValueError('record prefix/size')
        def unique(pairs):
            d={}
            for k,v in pairs:
                if k in d: raise ValueError('duplicate field')
                d[k]=v
            return d
        row=json.loads(line[len(PREFIX):],object_pairs_hook=unique)
        if not isinstance(row,dict) or set(row)!={'target','transport','route','phase','result'}: raise ValueError('schema')
        if any(v is not None and not isinstance(v,str) for v in row.values()): raise ValueError('field type')
        if row['route'] not in ROUTES: raise ValueError('route')
        if row['phase'] in {'tun','capture'}:
            results=({'interface_lost','name_unavailable'} if row['phase']=='tun'
                     else {'started','subscription_requested','core_event_seen'})
            valid=(row['target'] is None and row['transport']=='unknown' and row['route']=='unknown' and row['result'] in results)
        elif row['phase'] in {'tcp_connect','stream_setup','first_read','first_write'}:
            valid=(row['target']=='www.cloudflare.com' and row['transport']=='tcp'
                   and row['route'] in {'us-buyvm-1-reality','sgp-1-reality'}
                   and (row['result'] in ERRORS|{'returned'} or (row['phase'] in {'first_read','first_write'} and row['result']=='entered')))
        else:
            valid=(row['target']=='www.cloudflare.com' and row['transport'] in {'tcp','udp'} and ((row['phase']=='route' and row['result']=='route_observed') or (row['phase'] in {'dns','tls','dial'} and row['result'] in ERRORS)))
        if not valid: raise ValueError('enum combination')
        records.append(row)
    return records

def argv(serial,pid,since,adb='adb'):
    if not re.fullmatch(r'[A-Za-z0-9_.:-]{1,128}',serial): raise ValueError('serial')
    if not re.fullmatch(r'[1-9][0-9]{0,8}',pid): raise ValueError('PID')
    if not re.fullmatch(r'[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}',since): raise ValueError('since')
    # Capture only the selected process/tag/time in remote memory, never a file.
    # Check logcat's own status before grep/head can hide it. Only the fixed
    # status envelope and anchored diagnostic lines cross USB.
    remote=(
        "diag_payload=$(logcat -d -b main -v raw --pid="+pid+
        " -T "+shlex.quote(since)+" flutter:I '*:S' 2>/dev/null)\n"
        "diag_status=$?\n"
        'if [ "$diag_status" -ne 0 ]; then\n'
        "  printf 'VERSTRO_REL002_READ_STATUS logcat_failed %s\\n' \"$diag_status\"\n"
        "  exit 0\nfi\n"
        "printf 'VERSTRO_REL002_READ_STATUS ok 0\\n'\n"
        "printf '%s\\n' \"$diag_payload\" | grep -E '^VERSTRO_REL002_DIAG [{]' | head -n 17"
    )
    return [adb,'-s',serial,'shell',remote]

def _failure(stage,reason,code=None):
    return {'available':False,'stage':stage,'reason':reason,'exit_code':code,'records':[]}

def read_snapshot(serial,pid,since,runner=subprocess.run,adb='adb'):
    try:
        command=argv(serial,pid,since,adb)
    except ValueError:
        return _failure('input','invalid_identity')
    try:
        result=runner(command,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=20)
    except subprocess.TimeoutExpired:
        return _failure('adb_command','timeout')
    except OSError:
        return _failure('adb_command','unavailable')
    if result.returncode:
        return _failure('adb_command','command_failed',result.returncode)
    if result.stderr:
        return _failure('adb_command','stderr_present',result.returncode)
    if len(result.stdout)>8192:
        return _failure('validation','output_size',0)
    try:
        data=result.stdout.decode('utf-8',errors='strict')
    except UnicodeDecodeError:
        return _failure('validation','invalid_encoding',0)
    lines=data.splitlines()
    if not lines:
        return _failure('validation','missing_status',0)
    failed=re.fullmatch(r'VERSTRO_REL002_READ_STATUS logcat_failed ([1-9][0-9]{0,2})',lines[0])
    if failed:
        code=int(failed[1])
        if code<=255 and len(lines)==1:
            return _failure('logcat','command_failed',code)
        return _failure('validation','invalid_status',0)
    if lines[0]!='VERSTRO_REL002_READ_STATUS ok 0':
        return _failure('validation','missing_status',0)
    payload=lines[1:]
    if not payload or payload==['']:
        return _failure('selection','no_records',0)
    try:
        records=validate('\n'.join(payload))
    except json.JSONDecodeError:
        return _failure('validation','invalid_json',0)
    except ValueError as error:
        reasons={'output size':'output_size','record count':'record_limit',
                 'record prefix/size':'record_format','duplicate field':'duplicate_field',
                 'schema':'schema_mismatch','field type':'field_type','route':'route',
                 'enum combination':'enum_combination'}
        return _failure('validation',reasons.get(str(error),'malformed_record'),0)
    return {'available':True,'stage':'complete','reason':'records_validated',
            'exit_code':0,'records':records}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial',required=True)
    parser.add_argument('--pid',required=True)
    parser.add_argument('--since',required=True)
    parser.add_argument('--adb',default='adb')
    args=parser.parse_args()
    try:
        result=read_snapshot(args.serial,args.pid,args.since,adb=args.adb)
    except Exception:
        result=_failure('internal','unexpected')
    print(json.dumps(result,separators=(',',':')))
    return 0 if result['available'] else 1

if __name__=='__main__': sys.exit(main())
