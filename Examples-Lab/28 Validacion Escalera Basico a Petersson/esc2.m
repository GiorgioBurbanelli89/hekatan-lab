% PELDANO 2 afinado: P_cr vs malla y vs carga puntual / repartida
E=30000; nu=0.2; ft=3.33; GF=0.124; t=50; b=t; d=200; L=2000; Pcr=2*ft*b*d^2/(3*L);
for hc=[10 5 2.5]
 for rep=[0 1]
  xs=[0:20:900-20, 900:2*hc:960-2*hc, 960:hc:1000]; ys=0:hc:200; nxn=length(xs); nyn=length(ys);
  nid=@(i,j) (j-1)*nxn+i; XY=zeros(nxn*nyn,2);
  for j=1:nyn, for i=1:nxn, XY(nid(i,j),:)=[xs(i) ys(j)]; end; end
  els=zeros(0,4); for j=1:nyn-1, for i=1:nxn-1, els(end+1,:)=[nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)]; end; end
  fixd=[2*nid(1,1)]; for j=1:nyn, fixd=[fixd; 2*nid(nxn,j)-1]; end
  if rep, drv=[]; for i=1:nxn, if xs(i)>=980, drv=[drv; 2*nid(i,nyn)]; end; end
  else, drv=2*nid(nxn,nyn); end
  us=linspace(0.30,0.60,31);
  [PD2,dv2,~,fc]=lazo_dano(XY,els,t,E,nu,ft*ones(size(els,1),1),GF,2,fixd,drv,-1,us,[]);
  Pfc=interp1(PD2(:,1),-2*PD2(:,2),fc);
  fprintf('hc=%.1f reparto=%d: P_cr numerica = %.0f N | analitica = %.0f N -> %+.1f %%\n',hc,rep,Pfc,Pcr,100*(Pfc/Pcr-1));
 end
end
