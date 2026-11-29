#!/usr/bin/env bash
# Optional historical generator, NOT needed or invoked by verification.
set -euo pipefail
export RAMSEY_PREFIX="${RAMSEY_PREFIX:-${XDG_DATA_HOME:-$HOME/.local/share}/ramsey-blueprint}"
python3 - <<'PY'
import pathlib,subprocess,tempfile,shutil,os,json,hashlib
out=pathlib.Path(os.environ['RAMSEY_PREFIX']);(out/'bin').mkdir(parents=True,exist_ok=True)
commit='f13d74439a5b5c963ac5b02d05ce93a8098018b8'
with tempfile.TemporaryDirectory(prefix='cadical-build-') as tmp:
 src=pathlib.Path(tmp)/'cadical'
 subprocess.run(['git','init',str(src)],check=True)
 subprocess.run(['git','remote','add','origin','https://github.com/arminbiere/cadical.git'],cwd=src,check=True)
 subprocess.run(['git','fetch','--depth','1','origin',commit],cwd=src,check=True)
 subprocess.run(['git','checkout','--detach','FETCH_HEAD'],cwd=src,check=True)
 assert subprocess.check_output(['git','rev-parse','HEAD'],cwd=src,text=True).strip()==commit
 subprocess.run(['bash','configure'],cwd=src,check=True)
 subprocess.run(['make','-j2'],cwd=src,check=True)
 shutil.copy2(src/'build/cadical',out/'bin/cadical')
 meta={'repository':'https://github.com/arminbiere/cadical','commit':commit,'version':subprocess.check_output([str(out/'bin/cadical'),'--version'],text=True).strip(),'binary_sha256':hashlib.sha256((out/'bin/cadical').read_bytes()).hexdigest(),'role':'optional untrusted generator; not a verification dependency'}
 (out/'cadical.source.json').write_text(json.dumps(meta,indent=2)+'\n')
print(out/'bin/cadical')
PY
