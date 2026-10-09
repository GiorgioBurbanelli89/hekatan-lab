% ESCALERA DE VALIDACION: de lo basico a Petersson. Cada peldano tiene respuesta analitica o publicada.
E=30000; nu=0.2; ft=3.33; GF=0.124; t=50;
% ---------- PELDANO 1: viga SIN entalla, flexion 3 puntos, tramo ELASTICO (flecha) ----------
hc=5; xs=[0:20:900-20, 900:2*hc:960-2*hc, 960:hc:1000]; ys=0:hc:200; nxn=length(xs); nyn=length(ys);
nid=@(i,j) (j-1)*nxn+i; XY=zeros(nxn*nyn,2);
for j=1:nyn, for i=1:nxn, XY(nid(i,j),:)=[xs(i) ys(j)]; end; end
els=zeros(0,4); for j=1:nyn-1, for i=1:nxn-1, els(end+1,:)=[nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)]; end; end
top=nid(nxn,nyn); fixd=[2*nid(1,1); 2*nid(nxn,1:1)*0+0]; fixd=[2*nid(1,1)];
for j=1:nyn, fixd=[fixd; 2*nid(nxn,j)-1]; end
[PD,dv]=lazo_dano(XY,els,t,E,nu,ft*ones(size(els,1),1),GF,2,fixd,2*top,-1,[0.05],0.0003);
P=-2*PD(2,2); u=0.05; k_num=P/u;
b=t; d=200; L=2000; I_=b*d^3/12; G=E/(2*(1+nu)); A=b*d;
k_flex=48*E*I_/L^3; flecha_por_P=1/k_flex + 1/(4*(5/6)*G*A/ (L/1)) ; % PL^3/(48EI) + PL/(4 kGA)
k_tim=1/(L^3/(48*E*I_) + L/(4*(5/6)*G*A));
fprintf('PELDANO 1 (elastico, viga lisa 3PB): rigidez numerica = %.0f N/mm | Euler-Bernoulli = %.0f | Timoshenko = %.0f  -> error vs Timoshenko %.1f %%\n',k_num,k_flex,k_tim,100*(k_num/k_tim-1));
% ---------- PELDANO 2: PRIMERA GRIETA (carga de agrietamiento) ----------
P_cr=2*ft*b*d^2/(3*L);          % sigma = 3PL/(2 b d^2) = ft
us=linspace(0.02,0.9,45);
[PD2,dv2,~,fc]=lazo_dano(XY,els,t,E,nu,ft*ones(size(els,1),1),GF,2,fixd,2*top,-1,us,0.0003);
Pfc=interp1(PD2(:,1),-2*PD2(:,2),fc);
fprintf('PELDANO 2 (primera grieta): P_cr analitica = 2 ft b d^2/(3L) = %.0f N | numerica = %.0f N  -> diferencia %.1f %%\n',P_cr,Pfc,100*(Pfc/P_cr-1));
% ---------- PELDANO 3: ENERGIA DE FRACTURA y OBJETIVIDAD DE MALLA (barra a traccion) ----------
for h=[10 5 2.5]
  nx=round(200/h); ny=round(50/h); xs3=linspace(0,200,nx+1); ys3=linspace(0,50,ny+1);
  nid3=@(i,j) (j-1)*(nx+1)+i; XY3=zeros((nx+1)*(ny+1),2);
  for j=1:ny+1, for i=1:nx+1, XY3(nid3(i,j),:)=[xs3(i) ys3(j)]; end; end
  e3=zeros(nx*ny,4); ftE3=ft*ones(nx*ny,1); k=0;
  for j=1:ny, for i=1:nx, k=k+1; e3(k,:)=[nid3(i,j) nid3(i+1,j) nid3(i+1,j+1) nid3(i,j+1)]; if abs((xs3(i)+xs3(i+1))/2-100)<h/2+1e-9, ftE3(k)=0.95*ft; end; end; end
  fix3=[]; for j=1:ny+1, fix3=[fix3; 2*nid3(1,j)-1]; end; fix3=[fix3; 2*nid3(1,1)];
  drv3=[]; for j=1:ny+1, drv3=[drv3; 2*nid3(nx+1,j)-1]; end
  us3=[linspace(0.002,0.03,28) linspace(0.032,0.6,120)];
  [PD3]=lazo_dano(XY3,e3,t,E,nu,ftE3,GF,2,fix3,drv3,1,us3,0.0003);
  Pt=PD3(:,2); ut=PD3(:,1); Wtot=trapz(ut,Pt); Uel=0.5*Pt(end)^2/ (E*50*50/200);   % energia disipada = trabajo - elastica remanente
  Gd=(Wtot-Uel)/(50*t);
  fprintf('PELDANO 3 (barra a traccion, h=%.1f mm): pico = %.0f N (ft*A=%.0f) | G disipada = %.3f N/mm (GF=%.3f) -> %.1f %%\n',h,max(Pt),ft*50*t,Gd,GF,100*(Gd/GF-1));
end
