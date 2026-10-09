function [XYdef,els,dv]=muro_manabi_grieta_animada()
% =====================================================================================
%  MURO DE CONTENCION DE MANABI CON SISMO - la GRIETA crece EN VIVO mientras itera
% -------------------------------------------------------------------------------------
%  Misma seccion y cargas que "muro-manabi" de Hekatan Struct (membrana Q4, deformacion plana):
%  fuste 2.60 m (coronacion 0.25, pie 0.40), zapata 0.40 m, puntera 0.70, talon 1.90.
%  Cargas: PP + relleno sobre el talon + empuje de Coulomb (phi 30, delta 20, g 18.5)
%          + SISMO = Mononobe-Okabe (triangulo invertido) + inercia kh*PP, con kh NEC = 0.336.
%  Apoyo: muelles de balasto en la base (vertical ks, horizontal 0.5*ks), ks = 6.59 kg/cm3.
%  El SISMO se sube poco a poco (s = 0 .. 1.4; s = 1 es el kh de la NEC). En cada paso:
%  se resuelve, se actualiza el dano a traccion (hormigon SIN acero) y se dibuja la malla
%  deformada coloreada por el dano d (0..0.95).  m, kN, kPa.
% =====================================================================================
Hf=2.6; tf=0.4; tTop=0.25; tBase=0.40; toe=0.70; heel=1.90; L=1.0;
E=4700*sqrt(21)*1000; nu=0.2; gc=23; gs=18.5; phi=30; dl=20; kh=0.336;
ks=6.59*9806.65; ft=1500; sf=40; nstep=40; smax=1.4; visc=0.004;
Ep=E/(1-nu^2); nup=nu/(1-nu); D0=Ep/(1-nup^2)*[1 nup 0; nup 1 0; 0 0 (1-nup)/2];
% ---- coeficientes de empuje (Coulomb y Mononobe-Okabe, trasdos vertical, terreno horizontal) ----
f=phi*pi/180; d=dl*pi/180; psi=atan(kh);
Ka=cos(f)^2/(cos(d)*(1+sqrt(sin(f+d)*sin(f)/cos(d)))^2);
Kae=cos(f-psi)^2/(cos(psi)*cos(d+psi)*(1+sqrt(sin(f+d)*sin(f-psi)/cos(d+psi)))^2);
xb=toe+tBase; B=toe+tBase+heel;
% ---- malla: zapata 8 filas x 58 columnas, fuste 52 filas x 6 columnas ----
xs=[0:0.05:toe-0.05, toe+tBase*(0:6)/6, xb+0.05*(1:38)]; ncf=length(xs);   % 59 nudos por fila
nrf=8; nrs=52; NF=(nrf+1)*ncf; NN=NF+nrs*7;
XY=zeros(NN,2);
for r=0:nrf, for c=1:ncf, XY(r*ncf+c,:)=[xs(c), tf*r/nrf]; end; end
for k=1:nrs
  z=tf+Hf*k/nrs; xf=toe+(tBase-tTop)*(z-tf)/Hf;
  for m=0:6, XY(NF+(k-1)*7+m+1,:)=[xf+(xb-xf)*m/6, z]; end
end
els=zeros(nrf*(ncf-1)+nrs*6,4); e=0;
for r=0:nrf-1, for c=1:ncf-1, e=e+1; els(e,:)=[r*ncf+c r*ncf+c+1 (r+1)*ncf+c+1 (r+1)*ncf+c]; end; end
for k=1:nrs, for m=0:5
  if k==1, a=nrf*ncf+15+m; b=a+1; else a=NF+(k-2)*7+m+1; b=a+1; end
  e=e+1; els(e,:)=[a b NF+(k-1)*7+m+2 NF+(k-1)*7+m+1];
end; end
NE=e; ng=2*NN;
% ---- rigidez elemental, B en el centro (para la plasticidad), pesos ----
gp=[-1 -1;1 -1;1 1;-1 1]/sqrt(3);
Bc=cell(NE,1); Ke0=cell(NE,1); Dof=zeros(NE,8); Vole=zeros(NE,1);
for ee=1:NE
  co=XY(els(ee,:),:); Ke=zeros(8); vv=0;
  for q=1:4
    dN=shp(gp(q,1),gp(q,2)); J=dN*co; dJ=abs(det(J)); dNx=J\dN;
    Bq=Bm(dNx); Ke=Ke+Bq'*D0*Bq*dJ*L; vv=vv+dJ*L;
  end
  dN0=shp(0,0); Bc{ee}=Bm((dN0*co)\dN0); Ke0{ee}=Ke; Vole(ee)=vv;
  dd=zeros(1,8); for a=1:4, dd(2*a-1:2*a)=[2*els(ee,a)-1 2*els(ee,a)]; end; Dof(ee,:)=dd;
end
I=zeros(NE*64,1); Jj=I; V0=I;
for ee=1:NE, dd=Dof(ee,:); Ke=Ke0{ee};
  I((ee-1)*64+1:ee*64)=repmat(dd',8,1); Jj((ee-1)*64+1:ee*64)=reshape(repmat(dd,8,1),[],1); V0((ee-1)*64+1:ee*64)=Ke(:);
end
% ---- muelles de la base (fila 0): vertical ks*A, horizontal 0.5*ks*A ----
Isp=zeros(2*ncf,1); Vsp=Isp;
for c=1:ncf
  if c==1, w=(xs(2)-xs(1))/2; elseif c==ncf, w=(xs(c)-xs(c-1))/2; else w=(xs(c+1)-xs(c-1))/2; end
  Isp(2*c-1)=2*c-1; Vsp(2*c-1)=0.5*ks*w*L; Isp(2*c)=2*c; Vsp(2*c)=ks*w*L;
end
Ksp=sparse(Isp,Isp,Vsp,ng,ng);
% ---- cargas nodales: estatica (PP + relleno + empuje) y sismica (M-O + inercia) ----
Fs=zeros(ng,1); Fq=zeros(ng,1);
for ee=1:NE
  for a=1:4
    n=els(ee,a); Fs(2*n)=Fs(2*n)-gc*Vole(ee)/4; Fq(2*n-1)=Fq(2*n-1)-kh*gc*Vole(ee)/4;   % PP e inercia
  end
end
for c=21:ncf                                                   % relleno sobre el talon
  if c==ncf, w=(xs(c)-xs(c-1))/2; else w=(xs(c+1)-xs(c-1))/2; end
  n=nrf*ncf+c; Fs(2*n)=Fs(2*n)-gs*Hf*w*L;
end
dz=Hf/nrs;
for k=0:nrs                                                    % cara trasera del fuste
  if k==0, n=nrf*ncf+21; else n=NF+(k-1)*7+7; end
  zd=Hf-Hf*k/nrs;                                              % profundidad bajo la coronacion
  if k==0 || k==nrs, l=dz/2; else l=dz; end
  p=Ka*gs*zd; dp=(Kae-Ka)*gs*(Hf-zd);
  Fs(2*n-1)=Fs(2*n-1)-p*cos(d)*l*L;  Fs(2*n)=Fs(2*n)-p*sin(d)*l*L;
  Fq(2*n-1)=Fq(2*n-1)-dp*cos(d)*l*L; Fq(2*n)=Fq(2*n)-dp*sin(d)*l*L;
end
% ---- ablandamiento a traccion (curva de Abaqus escalada a ft) ----
cx=[0 0.0006 0.002 0.006]; cs=ft*[1 0.19 0.038 0.019];
dv=zeros(NE,1); epl=zeros(NE,3); epq=zeros(NE,1); U=zeros(ng,1); dts=1/nstep;
tip=NF+nrs*7-6;                                                % nudo de la coronacion (cara delantera)

figure('Color','w','Position',[60 60 1000 700]); colormap(jet(256));
for st=1:nstep                                              % --- cada paso = un cuadro ---
  s=smax*st/nstep; F=Fs+s*Fq;
  for it=1:15
    Vv=V0.*repelem(1-dv,64); K=sparse(I,Jj,Vv,ng,ng)+Ksp;
    Fpl=zeros(ng,1);
    for ee=1:NE, Fpl(Dof(ee,:))=Fpl(Dof(ee,:))+(1-dv(ee))*Vole(ee)*(Bc{ee}'*(D0*epl(ee,:)')); end
    U=K\(F+Fpl);
    dold=dv;
    for ee=1:NE
      sb=D0*(Bc{ee}*U(Dof(ee,:)')-epl(ee,:)');
      savg=(sb(1)+sb(2))/2; rad=sqrt(((sb(1)-sb(2))/2)^2+sb(3)^2); s1=savg+rad;
      th=0.5*atan2(2*sb(3), sb(1)-sb(2));
      if s1>ft
        c=cos(th); s2=sin(th); m=[c*c; s2*s2; 2*c*s2]; dl2=(s1-ft)/(m'*D0*m);
        if dl2>0, epl(ee,:)=epl(ee,:)+(dl2*m)'; epq(ee)=epq(ee)+dl2; end
      end
      if epq(ee)<=0, db=0;
      elseif epq(ee)<0.006, db=min(0.95,1-interp1(cx,cs,epq(ee))/ft);
      else db=min(0.95,1-cs(4)/ft); end
      dv(ee)=(dv(ee)+(dts/visc)*db)/(1+dts/visc);
    end
    if max(abs(dv-dold))<3e-3, break; end
  end
  % ---- dibujo del paso: malla deformada coloreada por el dano ----
  XYdef=XY+sf*[U(1:2:end) U(2:2:end)];
  cla; hold on;
  patch('Vertices',XYdef,'Faces',els,'FaceVertexCData',dv,'FaceColor','flat','EdgeColor',[.8 .8 .8],'LineWidth',0.2);
  plot([0 B B xb xb toe+tBase-tTop toe 0 0],[0 0 tf tf tf+Hf tf+Hf tf tf 0],'Color',[.35 .35 .35],'LineWidth',1);   % contorno sin deformar (aprox.)
  plot([xb B],[tf+Hf tf+Hf],'k-','LineWidth',1.5);              % superficie del relleno
  axis equal; axis([-0.3 B+0.5 -0.3 tf+Hf+0.3]); caxis([0 0.95]); colorbar;
  if s>=1, tag='  (kh NEC superado)'; else tag=''; end
  title(sprintf('Muro de Manabi - sismo s=%.2f (kh=%.3f)%s  d_{max}=%.3f  agrietados=%d  u_{cor}=%.2f mm', ...
        s, s*kh, tag, max(dv), sum(dv>0.5), 1000*U(2*tip-1)));
  drawnow;
end
fprintf('FIN: d_max=%.3f, elementos agrietados=%d de %d\n',max(dv),sum(dv>0.5),NE);
end
function dN=shp(xi,et)
dN=0.25*[-(1-et) (1-et) (1+et) -(1+et); -(1-xi) -(1+xi) (1+xi) (1-xi)];
end
function B=Bm(dNx)
B=zeros(3,8);
for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
end
