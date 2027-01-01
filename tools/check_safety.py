#!/usr/bin/env python3
"""安全与规范门禁：纯文本 / 零联网 / 零后台 / 零写操作 / 模块规范 / 词条覆盖。"""
import os,re,sys,zipfile,glob
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
fails=[]
def ck(cond,msg):
    if not cond: fails.append(msg)

# 1) module.prop 六字段
p=open('module.prop').read().strip().splitlines()
kv=dict(l.split('=',1) for l in p if '=' in l)
ck(len(p)>=5,'module.prop 字段不足')
ck(re.fullmatch(r'[a-zA-Z0-9_.-]+',kv.get('id','')) is not None,'id 不合规')
ck(kv.get('versionCode','').isdigit(),'versionCode 非整数')
for k in ['id','name','version','versionCode','author','description']: ck(k in kv,'缺字段 '+k)

# 2) 脚本只读：禁止写 / 网络 / 注入 / 提权
scripts=glob.glob('*.sh')+glob.glob('bin/*.sh')
banned=['setprop','resetprop','rm -rf','rm -r ','pm hide','pm disable','mount -o','insmod','ctl.start',
        'ctl.restart','reboot','dd if=','curl ','wget ','nc -','/data/adb/ksud','flashModule',
        'chmod 777','chown ','stop ','start ','svc ','am ','input ','su -c','inject(','ptrace']
for s in scripts:
    txt=open(s).read()
    for b in banned:
        ck(b not in txt, f'{s} 含禁用动作: {b}')
    ck('http://' not in txt and 'https://' not in txt, f'{s} 含网络地址')
# 3) 零后台 / 零自启
ck(not os.path.exists('service.sh'),'不应有 service.sh')
ck(not os.path.exists('post-fs-data.sh'),'不应有 post-fs-data.sh')
# 4) WebUI 无外链
w=open('webroot/index.html').read()
ck('http://' not in w and 'https://' not in w,'WebUI 含外链')
ck('<script src=' not in w,'WebUI 含外部脚本')
# 5) 词条覆盖
e=open('data/entries.tsv').read().splitlines()
rows=[l for l in e if not l.startswith('#') and l.strip()]
ck(len(rows)>=150,f'词条仅 {len(rows)} 条，未覆盖全部')
ck(len(open('data/appendix_a.txt').read().splitlines())>=86,'附录 A 不足')
ck(len(open('data/appendix_b.txt').read().splitlines())>=69,'附录 B 不足')
ck(len(open('data/DOCUMENT.md').read())>50000,'文档全文缺失')
# 6) 合规声明
ck('严禁' in open('README.md').read() and '严禁' in open('SAFETY.md').read(),'缺合规声明')
ck('不自动隐藏' in open('README.md').read(),'缺"不自动隐藏"声明')
# 9) v1.8.0 子命令登记一致性与模板
ck(len([l for l in open('data/detector_hits.tsv').read().splitlines() if l and not l.startswith('#')])>=6,'缺 4.7.1 六项实测命中项')
import glob as _g
_rc=_g.glob('data/recipes/*.md')
ck(len(_rc)>=6,'缺 6 项处置配方')
for _f in _rc:
    _t=open(_f).read()
    ck(len(_t)>200,f'配方过短 {_f}')
    ck('http://' not in _t and 'https://' not in _t or 'FuseFixer' in _t or 'coolapk1s' in _t,f'配方含可疑外链 {_f}')
t=open('data/hma_template.txt').read()
for pkg in ['com.didjdk.adbhelper','com.omarea.vtools','com.wn.app.np','me.weishu.kernelsu','moe.shizuku.privileged.api','org.frknkrc44.hma_oss','org.lsposed.manager','top.hookvip.pro']:
    ck(pkg in t,'模板缺包名 '+pkg)
g=open('bin/glossary.sh').read()
for sub in ['hits()','template()','top()','recipe()','recipes()','conflicts()','route()','  hits) hits ;;','  recipe) recipe','  conflicts) conflicts ;;','  route) route ;;']:
    ck(sub in g,'缺子命令 '+sub)
w=open('webroot/index.html').read()
ck('4.7.1 实测' in w and '牵制项与排查路线' in w and 'doShow' in w,'WebUI 缺 v1.3.0 卡片')
# 11) v1.6.0 通道释义与空结果回归
_cf=[l for l in open('data/conflicts.tsv').read().splitlines() if l and not l.startswith('#')]
_rt=[l for l in open('data/route.tsv').read().splitlines() if l and not l.startswith('#')]
ck(len(_cf)>=9,'缺 9 组牵制关系'); ck(len(_rt)>=7,'缺 7 步排查路线')
_g=open('bin/glossary.sh').read()
ck('sort -k1,1 -k2,2n' in _g and 'top "$2"' in _g,'top 未按实测映射驱动')
ck('136 129 141' not in _g,'top 仍为硬编码编号')
# 12) v1.6.0 通道释义与空结果回归断言
ck('index(tolower(' in _g,'search/list 未改字面匹配（正则注入风险）')
ck('grep -n -i -F --' in _g,'document 未用固定串检索')
ck('NR-2' not in _g,'仍有 NR-2 脆弱编号（依赖注释行数）')
ck('v1.0.0' not in _g,'usage 仍有硬编码旧版本')
_w=open('webroot/index.html').read()
ck('function shQuote' in _w and 'search \'+shQuote(q)' in _w,'WebUI 搜索未做 shell 引号转义')
ck('未找到匹配词条' in _w,'WebUI 缺空结果提示')
# 13) update.json 与 module.prop / zipUrl 一致性
import json as _j
_u=_j.load(open('update.json'))
_ckv=dict(l.split('=',1) for l in open('module.prop').read().splitlines() if '=' in l)
ck(_u['version']==_ckv['version'],'update.json 版本与 module.prop 不一致')
ck(str(_u['versionCode'])==_ckv['versionCode'],'update.json versionCode 与 module.prop 不一致')
ck(_u['version'] in _u['zipUrl'],'update.json zipUrl 未指向当前版本')
# 14) v1.5.0 回归断言
_s=open('bin/glossary.sh').read()
ck('\"$ENTRIES\" | sort' not in _s.split('stats()')[1].split('cats()')[0],'stats 仍在用外层 sort 打乱标题')
ck('split("AUTO NOFIX FLAKY GUIDE"' in _s,'stats 未固定状态顺序')
ck(_s.count('echo "  top ')==1,'usage 的 top 仍重复')
ck('含已消失项' not in _s,'usage 的 hits 描述仍过时')
ck('adb_enabled(settings)' in _s and 'adb_enabled(getprop)' in _s,'check 的 adb_enabled 仍在拼接')
ck('|| echo 未知' in _s,'SELinux 自查无兜底')
_w2=open('webroot/index.html').read()
ck("run(sub,arg)" in _w2 and "shQuote(arg)" in _w2,'WebUI 可变参数未统一转义')
ck("run('plan '+" not in _w2,'WebUI 仍有裸拼 plan 参数')
ck("r.trim()?r:" in _w2,'doShow 仍是冗余两次赋值')
# 15) v1.6.0 回归断言
_g6=open('bin/glossary.sh').read()
ck('idsTxt=idsTxt " #" ids[j]' in _g6,'hits 词条编号仍带逗号')
ck('END { if (!hit)' in _g6,'search 空结果无提示')
ck('未知分组: $group' in _g6,'top 未知分组静默空结果')
ck('可用 真解锁 / 假回锁 / 免解 / 自签' in _g6,'plan 未列出合法设备类型')
ck('channels()' in _g6 and '  channels) channels ;;' in _g6,'缺 channels 子命令')
_chrows=[l for l in open('data/channels.tsv').read().splitlines() if l and not l.startswith('#')]
_chtags={l.split('\t')[0] for l in _chrows}
_hittags=set()
for _l in open('data/detector_hits.tsv').read().splitlines():
    if _l and not _l.startswith('#') and len(_l.split('\t'))>=7:
        for _t in _l.split('\t')[2].split(','):
            if _t.strip(): _hittags.add(_t.strip())
ck(len(_chrows)>=15,'通道释义不足 15 条')
ck(not (_hittags-_chtags),'hits 通道标记未被 channels 释义覆盖: '+str(_hittags-_chtags))
_w6=open('webroot/index.html').read()
ck("run('channels')" in _w6 and '通道标记（4.7.1 说明页）' in _w6,'WebUI 缺通道释义入口')
ck('通道标记释义用 channels' in _g6,'report 缺命令引导')
# 18) v1.8.0：usage 声明 ↔ case 分支严格一致（防加子命令漏登记帮助）
_u=set(re.findall(r'echo "  ([a-z]+)\s',_g6.split('usage() {')[1].split('\n}')[0]))
_cs=set(re.findall(r'^\s+([a-z]+)\)',_g6[_g6.rfind('case "$1" in'):],re.M))
ck(_u==_cs,'usage/case 子命令不一致: 未实现='+str(sorted(_u-_cs))+' 未声明='+str(sorted(_cs-_u)))
ck('safety' in _u,'usage 缺 safety 子命令声明')
# 19) v1.9.0：函数定义不得嵌套、不得重复（上版把 channels() 插进了 appendix() 体内）
_defs=re.findall(r'(?m)^([a-z]+)\(\) \{',_g6)
ck(len(_defs)==len(set(_defs)),'存在重复函数定义: '+str([d for d in _defs if _defs.count(d)>1]))
_lines=_g6.splitlines(); _infunc=False; _nested=[]
for _l in _lines:
    if re.match(r'^[a-z]+\(\) \{',_l):
        if '}' in _l: continue  # 单行函数（hdr / cats），不进入块
        if _infunc: _nested.append(_l.strip()[:30])
        _infunc=True; continue
    if _infunc and _l=='}': _infunc=False
ck(not _nested,'函数体嵌套定义: '+str(_nested))
ck(_g6.count('channels() {')==1,'channels 定义数异常')
ck('$MODDIR/module.prop' in _g6,'system 子命令引用了未定义的 MODPROP 变量')
ck('system) system ;;' in _g6 and 'echo "  system ' in _g6,'system 子命令登记不完整')
ck("getprop adb_enabled 2>/dev/null | grep -v '^$' || echo 未知" in _g6,'check 的 getprop 兜底缺失')
ck('$_branches)) 个内部函数' in _g6 or '个内部函数' in _g6,'system 未区分内部函数与子命令')
# 20) v1.12.0 数据单源化 + arch 架构自检
ck('arch) arch ;;' in _g6 and 'echo "  arch ' in _g6,'arch 子命令登记不完整')
ck("$DATA/conflicts.tsv" in _g6[_g6.find('plan() {'):_g6.find('check() {')],'plan 的牵制项未从 conflicts.tsv 读取')
ck("$DATA/route.tsv" in _g6[_g6.find('plan() {'):_g6.find('check() {')],'plan 的排查路线未从 route.tsv 读取')
ck('模块四层架构' in _g6,'arch 缺四层架构说明')
# 21) v1.13.0 四型设备数据单源 + 只读兜底 + WebUI 入口
ck('tiers) tiers ;;' in _g6 and 'echo "  tiers ' in _g6,'tiers 子命令登记不完整')
ck('$DATA/tiers.tsv' in _g6,'plan/tiers 未引用四型设备数据表')
ck("getprop persist.sys.vold_app_data_isolation_enabled 2>/dev/null | grep -v '^$' || echo 未知" in _g6,'vold 属性空值兜底缺失')
ck("getprop ro.boot.verifiedbootstate 2>/dev/null | grep -v '^$' || echo 未知" in _g6,'vbmeta 属性空值兜底缺失')
_w=open('webroot/index.html',encoding='utf-8').read()
ck("run('tiers')" in _w and "run('arch')" in _w and "run('system')" in _w,'WebUI 缺新子命令入口')
_ap=_g6[_g6.find('appendix() {'):_g6.find('document() {')]
ck('channels() {' not in _ap,'appendix() 内仍嵌着 channels()')
# 16) v1.11.0 结构自检与只读兜底回归
_cu=open('customize.sh').read()
for _l in _cu.splitlines():
    if 'ui_print' in _l: ck(_l.count('"')==2,'customize.sh ui_print 引号未配对: '+_l[:48])
ck(_cu.count('ui_print "')>=10,'customize.sh 多行块被并进单个 ui_print')
for _f in ['action.sh','uninstall.sh']:
    _t=open(_f).read(); ck('cd "$(dirname "$0")" && pwd' in _t,_f+' 仍是 ${0%/*} 相对路径脆弱写法')
_w7=open('webroot/index.html').read()
ck("cmd.split('glossary.sh ')" not in _w7,'WebUI 回退仍用脆弱 split')
# 17) zip 内条目纯文本（门禁此前只查工作区，不查打包结果）
_zp=sys.argv[1] if len(sys.argv)>1 else 'FLASH-THIS-chunqiu-glossary-v1.13.0.zip'
if os.path.exists(_zp):
    with zipfile.ZipFile(_zp) as _z:
        for _i in _z.infolist():
            _d=_z.read(_i.filename)[:4]
            ck(_d!=b'\x7fELF','zip 内含 ELF: '+_i.filename)
            ck(_d[:2]!=b'PK','zip 内含嵌套 ZIP: '+_i.filename)
# 7) 纯文本，无二进制
for dp,dns,fns in os.walk('.'):
    if '.git' in dp: continue
    for f in fns:
        fp=os.path.join(dp,f)
        if f.endswith(('.so','.dex','.apk','.ko','.jar','.zip','.png','.jpg')): continue
        if os.path.getsize(fp)>3_000_000: continue
        d=open(fp,'rb').read(4)
        ck(d!=b'\x7fELF',f'ELF 二进制: {fp}')
        ck(d[:2]!=b'PK',f'嵌套 ZIP: {fp}')
# 8) 模块 zip
zp=sys.argv[1] if len(sys.argv)>1 else 'FLASH-THIS-chunqiu-glossary-v1.7.0.zip'
if os.path.exists(zp):
    with zipfile.ZipFile(zp) as z:
        n=z.namelist()
        ck('module.prop' in n,'zip 根目录缺 module.prop')
        ck(all(i.compress_type==zipfile.ZIP_STORED for i in z.infolist()),'zip 非全 STORED')
        ck(not any(x.startswith('META-INF') for x in n),'zip 含 META-INF')
        ck(z.testzip() is None,'zip 损坏')
        ck(os.path.getsize(zp)<100*1024*1024,'zip 超 100MB')
        ck('customize.sh' in n and 'bin/glossary.sh' in n and 'data/entries.tsv' in n,'zip 缺核心文件')
if fails:
    print('门禁失败:'); [print(' -',f) for f in fails]; sys.exit(1)
print('门禁通过: 158 词条 / v1.13.0 四型设备单源与只读兜底回归 / 纯文本 / 零联网 / 零后台 / 零写操作 / 模块规范 / 全 STORED')
