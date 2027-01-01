#!/bin/bash
# 本地复现 CI 打包：根目录精确 module.prop、全 ZIP_STORED、无符号链接、无 META-INF。
set -e
cd "$(dirname "$0")"
NAME="FLASH-THIS-chunqiu-glossary-v1.11.0.zip"
python3 - "$NAME" <<'PY'
import os,sys,zipfile
name=sys.argv[1]
skip={'build.sh','README.md','SAFETY.md','CHANGELOG.md','update.json','.gitignore','NOTICE.zip'}
roots=['module.prop','customize.sh','action.sh','uninstall.sh','bin','data','webroot','state','update.json','SAFETY.md','CHANGELOG.md','README.md']
files=[]
for r in roots:
    if os.path.isfile(r): files.append(r)
    elif os.path.isdir(r):
        for dp,dns,fns in os.walk(r):
            for f in fns:
                p=os.path.join(dp,f)
                if not os.path.islink(p): files.append(p)
files=sorted(set(files))
for p in files:
    assert not os.path.islink(p), '符号链接: '+p
    assert not p.startswith('META-INF'), '不应有 META-INF'
    if p.endswith(('.sh','.tsv','.txt','.md','.html','.json','.prop')):
        d=open(p,'rb').read()
        assert b'\x7fELF' not in d, 'ELF: '+p
with zipfile.ZipFile(name,'w',zipfile.ZIP_STORED) as z:
    for p in files: z.write(p,p)
print('已打包',name,'条目',len(files),'大小',os.path.getsize(name))
with zipfile.ZipFile(name) as z:
    assert 'module.prop' in z.namelist(), '根目录缺 module.prop'
    assert all(i.compress_type==zipfile.ZIP_STORED for i in z.infolist()), '非全 STORED'
PY
python3 tools/check_safety.py "$NAME"
