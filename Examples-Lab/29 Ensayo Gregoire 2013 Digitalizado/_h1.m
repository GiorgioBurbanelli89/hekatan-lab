% Probeta de Gregoire et al. 2013 (Dn=200, tramo 500, entalla 40, espesor 50) en Hekatan Lab: danio escalar + banda de fisura, ley EXPONENCIAL.
% Medio modelo (simetria en x=350). Apoyo en x=100. Carga puntual en x=350. CMOD = 2*|ux| del nodo de la boca de la entalla.
E=37000; nu=0.21; ft=3.9; GF=0.085; t=50;
if ~exist('hc','var'), hc=10; end
xs=[0:10:300-10, 300:hc:350]; ys=0:hc:200; nxn=length(xs); nyn=length(ys);
nid=@(i,j) (j-1)*nxn+i; XY=zeros(nxn*nyn,2);
for j=1:nyn, for i=1:nxn, XY(nid(i,j),:)=[xs(i) ys(j)]; end; end
els=zeros(0,4);
for j=1:nyn-1, for i=1:nxn-1
  if xs(i)>=350-hc && ys(j)<40, continue; end       % entalla: 1 columna (hc) por mitad = 2*hc de ancho total, 40 de alto
  els(end+1,:)=[nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)];
end, end
iap=find(abs(xs-100)<1e-9); fixd=[2*nid(iap,1)];        % apoyo: uy=0 en (100,0)
for j=1:nyn, if ys(j)>=40, fixd=[fixd; 2*nid(nxn,j)-1]; end, end   % simetria: ux=0 sobre la entalla
top=nid(nxn,nyn); drv=2*top;
im=find(abs(xs-(350-hc))<1e-9); nm=nid(im,1);        % nodo de la boca de la entalla (x=350-hc,y=0)
us=linspace(0.004,0.30,90);
[PD,dv]=lazo_dano_e(XY,els,t,E,nu,ft*ones(size(els,1),1),GF,3,fixd,drv,-1,us,[],[2*nm-1 2*top-1]);
P=-2*PD(2:end,2)/1000; cmod=2*abs(PD(2:end,3));   % kN, mm
[Pp,ip]=max(P); fprintf('LAB pico = %.2f kN a CMOD %.3f mm | filas de elementos agrietadas (d>0.5): %d\n',Pp,cmod(ip),sum(dv>0.5));
cmq=[0.01 0.02 0.035 0.05 0.075 0.1 0.15 0.2 0.3]; cmL=[0; cmod]; PL=[0; P];
[cmL,iu]=unique(cmL); PL=PL(iu);
fprintf('  CMOD(mm)   Lab(kN)   Ensayo(kN)   dif %%\n');
cmx=[0.00001 0.00501 0.01001 0.01501 0.02001 0.02501 0.03001 0.03501 0.04001 0.04501 0.05001 0.05501 0.06001 0.06501 0.07001 0.07501 0.08001 0.08501 0.09001 0.09501 0.10001 0.10501 0.11001 0.11501 0.12001 0.12501 0.13000 0.13501 0.14001 0.14501 0.15001 0.15501 0.16001 0.16501 0.17001 0.17501 0.18001 0.18501 0.19001 0.19501 0.20001 0.20500 0.21001 0.21501 0.22001 0.22501 0.23000 0.23500 0.24001 0.24501 0.25000 0.25500 0.26001 0.26500 0.27000 0.27501 0.28001 0.28500 0.29001 0.29501 0.30000]; Px=[0.00000 1.90985 3.72987 5.28994 6.41996 7.11001 7.52001 7.67001 7.67001 7.56999 7.44005 6.99998 6.51003 6.19000 5.92996 5.68998 5.17991 4.64988 4.37994 4.13991 3.90990 3.70985 3.51986 3.32988 3.14987 2.97987 2.86990 2.74986 2.63988 2.54986 2.44984 2.34987 2.25985 2.16984 2.08983 1.98986 1.90985 1.81984 1.73983 1.65982 1.58982 1.51982 1.44982 1.39983 1.33984 1.28980 1.23982 1.18983 1.14980 1.10982 1.06979 1.03982 0.99979 0.96982 0.93980 0.90978 0.87981 0.84978 0.82982 0.79980 0.77978];
for q=cmq
  if q<=cmL(end), pl=interp1(cmL,PL,q); pe=makima(cmx,Px,q); fprintf('  %.3f      %.2f       %.2f      %+.1f\n',q,pl,pe,100*(pl/pe-1)); end
end
figure; hold on; grid on;
cf=linspace(0,min(cmL(end),cmx(end)),300);
plot(cf,makima(cmx,Px,cf),'-','Color',[0.1 0.3 0.8],'LineWidth',1.5);
plot(cmx,Px,'o','MarkerSize',3,'Color',[0.8 0.05 0.05]);
plot(cmL,PL,'-','Color',[0.1 0.6 0.2],'LineWidth',1.5);
xlabel('CMOD (mm)'); ylabel('Carga (kN)'); legend('Ensayo (Akima)','Ensayo digitalizado','Hekatan Lab'); title('Gregoire 2013: Lab vs ensayo');
