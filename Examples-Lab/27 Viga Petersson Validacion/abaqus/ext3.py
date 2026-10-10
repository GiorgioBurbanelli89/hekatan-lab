from odbAccess import openOdb
import re
s=open('pet_cdp.inp').read()
m=re.search(r'\*Nset, nset=TOP\n(.*?)\*',s,re.S); TOP=set(int(x) for x in m.group(1).replace('\n',',').split(',') if x.strip())
o=openOdb('pet_cdp.odb'); st=o.steps.values()[0]; f=open('abq_curve.csv','w')
for fr in st.frames:
    u=0;tot=0
    for v in fr.fieldOutputs['RF'].values:
        if v.nodeLabel in TOP: tot+=v.data[1]
    for v in fr.fieldOutputs['U'].values:
        if v.nodeLabel in TOP: u=-v.data[1]; break
    dm=0
    if 'DAMAGET' in fr.fieldOutputs: dm=max(v.data for v in fr.fieldOutputs['DAMAGET'].values)
    f.write('%.6f,%.4f,%.4f\n'%(u,-2*tot,dm))
f.close()
