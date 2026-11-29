#!/usr/bin/env bash
# Reference Linux x86_64 installer; uses upstream released compiler output.
set -euo pipefail
export RAMSEY_PREFIX="${RAMSEY_PREFIX:-${XDG_DATA_HOME:-$HOME/.local/share}/ramsey-blueprint}"
python3 - <<'PY'
import pathlib,subprocess,tempfile,shutil,os,hashlib,json,platform
if platform.system()!='Linux' or platform.machine() not in ('x86_64','amd64'):
 raise SystemExit('Reference released assembly is Linux x86_64; use upstream platform build instructions.')
out=pathlib.Path(os.environ['RAMSEY_PREFIX']);(out/'bin').mkdir(parents=True,exist_ok=True)
commit='033aad53d1733bd4b8ca41cf6f1b5fb5d84f8de2'
with tempfile.TemporaryDirectory(prefix='cake-lpr-build-') as tmp:
 src=pathlib.Path(tmp)/'cake_lpr'
 subprocess.run(['git','init',str(src)],check=True)
 subprocess.run(['git','remote','add','origin','https://github.com/tanyongkiam/cake_lpr.git'],cwd=src,check=True)
 subprocess.run(['git','fetch','--depth','1','origin',commit],cwd=src,check=True)
 subprocess.run(['git','checkout','--detach','FETCH_HEAD'],cwd=src,check=True)
 assert subprocess.check_output(['git','rev-parse','HEAD'],cwd=src,text=True).strip()==commit
 checks={}
 for line in (src/'cake_lpr.sha256').read_text().splitlines():
  if not line.strip():continue
  expected,name=line.split(maxsplit=1);name=name.strip().lstrip('*');actual=hashlib.sha256((src/name).read_bytes()).hexdigest()
  if actual!=expected:raise SystemExit('Released source checksum mismatch: '+name)
  checks[name]=actual
 subprocess.run(['make'],cwd=src,check=True)
 shutil.copy2(src/'cake_lpr',out/'bin/cake_lpr')
 meta={'repository':'https://github.com/tanyongkiam/cake_lpr','commit':commit,'source_checksums_verified':checks,'binary_sha256':hashlib.sha256((out/'bin/cake_lpr').read_bytes()).hexdigest(),'compiler':subprocess.check_output(['cc','--version'],text=True).splitlines()[0],'qualification':'Run verify_release.py:13 positives AND genuine SAT negative before trusting this build.','license':'See upstream; no upstream tool is vendored by this project.'}
 (out/'cake_lpr.source.json').write_text(json.dumps(meta,indent=2)+'\n')
print(out/'bin/cake_lpr')
PY
