#!/usr/bin/env python3
"""One-command offline verification of a fresh release copy. Python stdlib only.
Never invokes a SAT solver, installer, old workspace, or previous archive.
Linux Landlock is required by default; --sandbox off is an explicit weaker mode.
"""
from pathlib import Path
import argparse,ctypes,errno,hashlib,json,os,re,shutil,signal,subprocess,sys,tempfile,time
ROOT=Path(__file__).resolve().parents[1]
TARGETS=['RamseyBlueprint.Main','RamseyBlueprint.Stage2B','RamseyBlueprint.PureKernel','RamseyBlueprint.NativeVerified.Ramsey44']
STANDARD={'propext','Classical.choice','Quot.sound'}

def save(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,indent=2)+'\n')
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def require(test,msg):
 if not test:raise RuntimeError(msg)
def manifest(root):
 d=json.loads((root/'MANIFEST.json').read_text())['sha256']
 for rel,h in d.items():
  p=Path(rel);require(not p.is_absolute() and '..' not in p.parts,'unsafe manifest path');require(digest(root/p)==h,'hash mismatch: '+rel)
 return d

def sandbox(root,lake,cake,blocked):
 if sys.platform!='linux':raise RuntimeError('Landlock isolation requires Linux; use --sandbox off explicitly on other systems.')
 lib=ctypes.CDLL(None,use_errno=True);abi=lib.syscall(444,0,0,1);require(abi>=3,'Landlock ABI>=3 required')
 class Ruleset(ctypes.Structure):_fields_=[('handled_access_fs',ctypes.c_uint64)]
 class PathRule(ctypes.Structure):_layout_='ms';_pack_=1;_fields_=[('allowed_access',ctypes.c_uint64),('parent_fd',ctypes.c_int)]
 allrights=(1<<15)-1;read_exec=(1<<0)|(1<<2)|(1<<3);attrs=Ruleset(allrights);fd=lib.syscall(444,ctypes.byref(attrs),ctypes.sizeof(attrs),0);require(fd>=0,'Landlock create failed')
 def allow(path,rights):
  p=Path(path)
  if not p.exists():return
  if p.is_file():rights&=(1<<0)|(1<<1)|(1<<2)|(1<<14)
  f=os.open(p,os.O_PATH|os.O_CLOEXEC)
  try:
   rule=PathRule(rights,f);ok=lib.syscall(445,fd,1,ctypes.byref(rule),0);require(ok==0,f'Landlock path rule failed: errno={ctypes.get_errno()}')
  finally:os.close(f)
 for p in ['/usr','/lib','/lib64','/bin','/sbin','/opt','/etc','/proc','/sys']:allow(p,read_exec)
 allow('/dev',allrights);allow(root,allrights);allow(Path(lake).parent.parent,read_exec);allow(cake,read_exec)
 require(lib.prctl(38,1,0,0,0)==0,'NO_NEW_PRIVS failed')
 require(lib.syscall(446,fd,0)==0,'Landlock restrict_self failed');os.close(fd)
 checks=[]
 for name in blocked:
  try:
   with open(name,'rb') as f:f.read(1)
  except PermissionError:checks.append({'outside_file_access':'DENIED','errno':errno.EACCES})
  except OSError as exc:raise RuntimeError('Deny probe must name an existing inaccessible file') from exc
  else:raise RuntimeError('Sandbox failed: outside input readable')
 return {'mode':'Linux Landlock','ABI':abi,'enforced':True,'outside_access_probes':checks,'write_scope':'fresh temporary copy only; device IO permitted','read_scope':'temporary copy, installed toolchain/checker, system runtime; no home/workspace access'}

def run(label,cmd,out,seconds=600,require_zero=True):
 start=time.monotonic();timed=False;usage=None;log=out/(label+'.log')
 with log.open('wb') as f:
  p=subprocess.Popen(cmd,cwd=ROOT,stdout=f,stderr=subprocess.STDOUT,start_new_session=True)
  while True:
   done,status,usage0=os.wait4(p.pid,os.WNOHANG)
   if done:p.returncode=os.waitstatus_to_exitcode(status);usage=usage0;break
   if time.monotonic()-start>seconds:
    timed=True;os.killpg(p.pid,signal.SIGKILL);_,status,usage=os.wait4(p.pid,0);p.returncode=os.waitstatus_to_exitcode(status);break
   time.sleep(.1)
 row={'command':cmd,'exit_code':p.returncode,'timeout':timed,'wall_seconds':time.monotonic()-start,'max_individual_process_RSS_KiB':usage.ru_maxrss,'RSS_note':'Linux wait4 high-water, not simultaneous process-tree sum'};save(out/(label+'.json'),row)
 require(not timed and (not require_zero or p.returncode==0),label+' failed; see '+log.name);print(label,round(row['wall_seconds'],3),'s',flush=True);return row,log.read_text()

def closure(module):
 seen=set()
 def walk(name):
  if name in seen:return
  seen.add(name);p=ROOT/(name.replace('.','/')+'.lean')
  if p.exists():
   for line in p.read_text().splitlines():
    if line.startswith('import '):
     for child in line.split()[1:]:walk(child)
 walk(module);return sorted(seen)
def axiom_set(text,name):
 mm=re.search(re.escape("'"+name+"'")+r' depends on axioms:\s*\[([^\]]*)\]',text,re.S)
 require(mm is not None,'missing axiom output: '+name)
 return {x.strip() for x in mm.group(1).split(',') if x.strip()}

def worker(a):
 out=ROOT/'_verification';out.mkdir();result={'all_gates_passed':False,'fresh_copy_no_lake':not (ROOT/'.lake').exists(),'no_new_search':True,'no_new_Lean_proofs':True};save(out/'result.json',result)
 try:
  require(result['fresh_copy_no_lake'],'fresh .lake must not exist')
  result['filesystem_isolation']=sandbox(ROOT,a.lake,a.cake_lpr,a.deny_probe) if a.sandbox=='required' else {'enforced':False,'mode':'explicit sandbox off'}
  manifest(ROOT);result['manifest_hashes_passed']=True
  provenance=json.loads((ROOT/'SOURCE_PROVENANCE.json').read_text())
  for name,v in provenance['approved_unchanged_files'].items():require(digest(ROOT/name)==v['sha256'],'approved byte copy mismatch: '+name)
  result['approved_source_copies_passed']=True;result['tool_binary_SHA256']={'lake':digest(Path(a.lake)),'cake_lpr':digest(Path(a.cake_lpr))}
  _,version=run('lean_version',[a.lake,'env','lean','--version'],out,30);require('version 4.16.0' in version,'Lean4.16.0 required');result['Lean_version']=version.strip()
  imports={k:closure(k) for k in ['RamseyBlueprint.Main','RamseyBlueprint.Stage2B','RamseyBlueprint.PureKernel']}
  for name,mods in imports.items():
   require(not any('NativeVerified' in m for m in mods),'native import leak: '+name)
   for module in mods:
    p=ROOT/(module.replace('.','/')+'.lean')
    if p.exists():
     text=re.sub(r'/\-.*?\-/','',p.read_text(),flags=re.S);text=re.sub(r'--[^\n]*','',text)
     require(not re.search(r'\b(native_decide|sorry|admit|axiom)\b',text),'unapproved pure source token: '+module)
  save(out/'import_isolation.json',imports);result['import_isolation_passed']=True
  builds={}
  for target in TARGETS:builds[target]=run('build_'+target.replace('.','_'),[a.lake,'build',target],out,600)[0]
  result['clean_builds']=builds
  _,pure33=run('axioms_pure33',[a.lake,'env','lean','-M','1024','-s','32768','RamseyBlueprint/Main.lean'],out,120)
  _,pure34=run('axioms_PureKernel',[a.lake,'env','lean','-M','1024','-s','32768','RamseyBlueprint/PureKernel.lean'],out,120)
  _,native=run('axioms_NativeVerified',[a.lake,'env','lean','-M','1024','-s','32768','RamseyBlueprint/NativeVerified/Audit.lean'],out,120)
  require(not any(x in pure33+pure34 for x in ['sorryAx','Lean.ofReduceBool']),'pure axiom leak');require('sorryAx' not in native,'native sorryAx')
  ax={'RamseyBlueprint.ramsey33_le_6':sorted(axiom_set(pure33,'RamseyBlueprint.ramsey33_le_6')),'RamseyBlueprint.ramsey34_le_9':sorted(axiom_set(pure34,'RamseyBlueprint.ramsey34_le_9')),'RamseyBlueprint.NativeVerified.ramsey44_le_18':sorted(axiom_set(native,'RamseyBlueprint.NativeVerified.ramsey44_le_18'))}
  require(set(ax['RamseyBlueprint.ramsey33_le_6'])==STANDARD,'R33 axiom set');require(set(ax['RamseyBlueprint.ramsey34_le_9'])==STANDARD,'R34 axiom set');require(set(ax['RamseyBlueprint.NativeVerified.ramsey44_le_18'])==STANDARD|{'Lean.ofReduceBool'},'R44 axiom set');result['axioms']=ax;result['axiom_gates_passed']=True
  checker=[a.cake_lpr,'--CML_HEAP_SIZE=512','--CML_STACK_SIZE=64'];positive=[]
  names=[('r3_4_n9_sym0','.trim.lrat'),('r4_4_n18_sym0','.trim.lrat')]+[(f'leaf_{i}.basis','.lrat') for i in range(11)]
  for name,extension in names:
   row,text=run('cake_'+name,checker+['certificates/'+name+'.cnf','certificates/'+name+extension],out,120);require('s VERIFIED UNSAT' in text.splitlines(),'missing exact cake success marker');positive.append(dict(row,input=name,accepted=True))
  result['cake_positive_inputs']=positive
  # Negative control may exit0: semantic rejection, not exit code alone, matters.
  row,text=run('cake_negative_control',checker+['certificates/negative_control.cnf','certificates/negative_control.lrat'],out,30,require_zero=False)
  require('s VERIFIED UNSAT' not in text.splitlines() and 'Checking failed' in text,'SAT negative control not semantically rejected');result['SAT_negative_control']=dict(row,semantic_rejection_confirmed=True)
  # Bind regenerated mathematical CNFs to both external reference inputs.
  exports=[]
  for s,t,n in [(3,4,9),(4,4,18)]:
   label=f'export_{s}_{t}_{n}';row,text=run(label,[a.lake,'env','lean','--run','scripts/export_sym_cnf.lean',str(s),str(t),str(n)],out,120);require((out/(label+'.log')).read_bytes()==(ROOT/f'certificates/r{s}_{t}_n{n}_sym0.cnf').read_bytes(),'CNF byte mismatch');exports.append({'parameters':[s,t,n],'byte_equal':True})
  result['CNF_exports']=exports
  # Token-for-token binding of native embedded data to the external R44 trace.
  sys.path.insert(0,str(ROOT/'scripts'));from compact_lrat import decode_tokens,event_tokens
  from general_sat import read_lrat
  source=(ROOT/'RamseyBlueprint/NativeVerified/Ramsey44Data.lean').read_text();encoded=re.search(r': String := "([A-Za-z0-9+/]+)"',source).group(1)
  require(decode_tokens(encoded)==event_tokens(read_lrat(ROOT/'certificates/r4_4_n18_sym0.trim.lrat',6136)),'native token binding mismatch');result['native_trace_binding_passed']=True
  manifest(ROOT);result['all_gates_passed']=True;result['old_workspace_or_archive_required']=False;save(out/'result.json',result);print('PASS: clean builds, isolated axioms,13 Cake positives, SAT negative, data/CNF binding.',flush=True)
 except Exception as exc:
  result['error']=str(exc);save(out/'result.json',result);raise

def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--lake');ap.add_argument('--cake-lpr');ap.add_argument('--output',type=Path,default=ROOT/'verification');ap.add_argument('--sandbox',choices=['required','off'],default='required');ap.add_argument('--worker',action='store_true',help=argparse.SUPPRESS);ap.add_argument('--deny-probe',action='append',default=[],help=argparse.SUPPRESS);a=ap.parse_args()
 if a.worker:worker(a);return
 require(not a.output.exists(),'Output already exists; choose a new --output directory to preserve prior evidence.')
 entries=manifest(ROOT);temp=Path(tempfile.mkdtemp(prefix='ramsey-release-verify-'));work=temp/'ramsey-blueprint-v1.0';work.mkdir()
 for rel in list(entries)+['MANIFEST.json']:
  dest=work/rel;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(ROOT/rel,dest)
 prefix=Path(os.environ.get('RAMSEY_PREFIX',Path(os.environ.get('XDG_DATA_HOME',Path.home()/'.local/share'))/'ramsey-blueprint'))
 lake=a.lake or shutil.which('lake') or str(prefix/'bin/lake');cake=a.cake_lpr or shutil.which('cake_lpr') or str(prefix/'bin/cake_lpr')
 lake=os.path.abspath(shutil.which(lake) or lake);cake=str(Path(shutil.which(cake) or cake).resolve());require(Path(lake).is_file() and Path(cake).is_file(),'Install Lean and cake_lpr first; see README.')
 # Resolve elan proxies in the NEW copy, never in the caller project.
 pre=subprocess.run([lake,'env','lean','--print-prefix'],cwd=work,capture_output=True,text=True,timeout=60);require(pre.returncode==0,'Cannot resolve installed Lean toolchain');toolchain=Path(pre.stdout.strip().splitlines()[-1]);lake=str(toolchain/'bin/lake');require(Path(lake).is_file(),'Resolved lake missing')
 for name in ['home','tmp','cache']:(work/('_'+name)).mkdir()
 env={'PATH':str(Path(lake).parent)+':/usr/local/bin:/usr/bin:/bin','HOME':str(work/'_home'),'TMPDIR':str(work/'_tmp'),'XDG_CACHE_HOME':str(work/'_cache'),'LANG':'C.UTF-8','LC_ALL':'C.UTF-8','LEAN_NUM_THREADS':'1','PYTHONDONTWRITEBYTECODE':'1'}
 cmd=[sys.executable,str(work/'scripts/verify_release.py'),'--worker','--lake',lake,'--cake-lpr',cake,'--sandbox',a.sandbox,'--deny-probe',str(ROOT/'README.md')]
 for name in a.deny_probe:cmd+=['--deny-probe',str(Path(name).resolve())]
 result=subprocess.run(cmd,cwd=work,env=env)
 if (work/'_verification').exists():shutil.copytree(work/'_verification',a.output)
 else:a.output.mkdir(parents=True)
 save(a.output/'invocation.json',{'fresh_temporary_root':str(work),'exit_code':result.returncode,'original_release_not_used_as_build_root':True,'environment_sanitized':True,'source_manifest_SHA256':digest(ROOT/'MANIFEST.json'),'sandbox_mode':a.sandbox})
 require(result.returncode==0,'Verification failed; evidence preserved at '+str(a.output));require(json.loads((a.output/'result.json').read_text())['all_gates_passed'],'incomplete verification')
 print('Verification evidence:',a.output);shutil.rmtree(temp)
if __name__=='__main__':main()
