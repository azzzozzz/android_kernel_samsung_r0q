#!/usr/bin/env python3
import hashlib, json, sys
from pathlib import Path
home=Path(__file__).resolve().parent
def require(ok, message):
    if not ok: raise SystemExit(message)
mode, name=sys.argv[1:]
root=Path(name)
if mode=='source':
    for filename,digest in json.loads((home/'source-hashes.json').read_text()).items():
        require(hashlib.sha256((root/filename).read_bytes()).hexdigest()==digest,'Unexpected source: '+filename)
    print('Pinned source inputs verified')
elif mode=='config':
    cfg=set(root.read_text().splitlines())
    for k in ('ARM64 KPROBES KSU KSU_SUSFS MODULES MODVERSIONS CFI_CLANG ANDROID_BINDER_IPC ANDROID_BINDERFS ANDROID_VENDOR_HOOKS ANDROID_KABI_RESERVE BPF_SYSCALL BPF_JIT FS_ENCRYPTION FS_ENCRYPTION_INLINE_CRYPT BLK_INLINE_ENCRYPTION F2FS_FS EXT4_FS EROFS_FS SECURITY_SELINUX TMPFS_XATTR IKCONFIG').split():
        require('CONFIG_'+k+'=y' in cfg,'Missing CONFIG_'+k)
    for k in ('CONFIG_LOCALVERSION="-r0q-a17"','CONFIG_UNUSED_KSYMS_WHITELIST="abi_symbollist.raw"'):
        require(k in cfg,'Config drift: '+k)
    print('r0q config checks passed')
elif mode=='crc':
    expected=json.loads((home/'wlan-kernel-crcs.json').read_text())
    actual={}
    for row in root.read_text().splitlines():
        cols=row.split()
        if len(cols)>=3 and cols[2]=='vmlinux':
            actual[cols[1]]=f'{int(cols[0],16):08x}'
    bad=[key for key,v in expected.items() if actual.get(key)!=v]
    for key in bad: print(key,expected[key],actual.get(key,'missing'))
    require(not bad, str(len(bad))+' kernel CRCs missing or different. Do not deploy.')
    print('403 WLAN kernel imports match. Vendor-to-vendor imports and all other drivers remain unverified.')
else: raise SystemExit('Use source, config or crc')
