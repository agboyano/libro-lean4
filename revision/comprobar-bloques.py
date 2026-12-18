import re, sys
def blocks(md):
    out=[]; cur=None; lang=None
    for ln in open(md,encoding='utf-8').read().split('\n'):
        l = re.sub(r'^> ?','',ln)
        m = re.match(r'^```(\w*)\s*$', l)
        if m:
            if cur is None: cur=[]; lang=m.group(1)
            else: out.append((lang,cur)); cur=None
        elif cur is not None: cur.append(l)
    assert cur is None, "bloque sin cerrar"
    return out
def norm(lines): return [x.rstrip() for x in lines if x.strip()]
def filelines(f):
    res=[]
    for x in open(f,encoding='utf-8').read().split('\n'):
        x=x.rstrip()
        if not x.strip() or x.strip()=='--': continue
        alts={x}
        if x.startswith('-- '): alts.add(x[3:])
        elif x.startswith('--'): alts.add(x[2:])
        res.append(alts)
    return res
def find(block, fl):
    n=len(block)
    for i in range(len(fl)-n+1):
        if all(block[j] in fl[i+j] for j in range(n)): return True
    return False
md, files = sys.argv[1], sys.argv[2:]
fls=[filelines(f) for f in files]
bad=0; tot=0
for lang, b in blocks(md):
    if lang=='': print("SIN ETIQUETA:", b[:2]); bad+=1; continue
    if lang not in ('lean','text'): continue
    nb=norm(b)
    # las salidas de #print mostradas como `text` y los cálculos a mano pueden no estar
    tot+=1
    if not any(find(nb, fl) for fl in fls):
        bad+=1; print(f"NO ENCONTRADO [{lang}]:"); print('\n'.join('   '+x for x in nb[:6]))
print(f"{tot} bloques, {bad} sin encontrar")
