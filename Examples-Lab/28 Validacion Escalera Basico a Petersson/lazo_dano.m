function [PD,dv,U,firstcrack]=lazo_dano(XY,els,t,E,nu,ftE,GF,law,fixd,drvd,drvdir,uvals,visc)
% Lazo de dano a traccion (Q4 tension plana + Rankine + banda de fisura + viscosidad).
% Control por desplazamiento: grados 'drvd' se mueven drvdir*u; 'fixd' = 0. N, mm, MPa.
% law: 1 = ablandamiento lineal (wu=2GF/ft) ; 2 = bilineal de Petersson.
% PD = [u, suma de reacciones en drvd]; firstcrack = primer u con algun s1>ft.
NE=size(els,1); NN=size(XY,1); ng=2*NN;
D0=E/(1-nu^2)*[1 nu 0; nu 1 0; 0 0 (1-nu)/2];
gp=[-1 -1;1 -1;1 1;-1 1]/sqrt(3);
Bc=cell(NE,1); Ke0=cell(NE,1); Dof=zeros(NE,8); Ae=zeros(NE,1); Vole=zeros(NE,1);
for ee=1:NE
  co=XY(els(ee,:),:); Ke=zeros(8); vv=0;
  for q=1:4
    dN=shp(gp(q,1),gp(q,2)); J=dN*co; dJ=abs(det(J)); dNx=J\dN;
    Bq=Bm(dNx); Ke=Ke+Bq'*D0*Bq*dJ*t; vv=vv+dJ;
  end
  dN0=shp(0,0); Bc{ee}=Bm((dN0*co)\dN0); Ke0{ee}=Ke; Ae(ee)=vv; Vole(ee)=vv*t;
  dd=zeros(1,8); for a=1:4, dd(2*a-1:2*a)=[2*els(ee,a)-1 2*els(ee,a)]; end; Dof(ee,:)=dd;
end
he=sqrt(Ae);
I=zeros(NE*64,1); Jj=I; V0=I;
for ee=1:NE, dd=Dof(ee,:); Ke=Ke0{ee};
  I((ee-1)*64+1:ee*64)=repmat(dd',8,1); Jj((ee-1)*64+1:ee*64)=reshape(repmat(dd,8,1),[],1); V0((ee-1)*64+1:ee*64)=Ke(:);
end
used=unique(reshape(els,[],1)); usedof=sort([2*used-1; 2*used]);
free=setdiff(usedof,[fixd(:); drvd(:)]);
dv=zeros(NE,1); epl=zeros(NE,3); epq=zeros(NE,1); nstep=length(uvals); dts=1/nstep;
epl_c=epl; epq_c=epq; dv_c=dv;   % estado CONVERGIDO al inicio del paso
PD=zeros(nstep+1,2); firstcrack=NaN; U=zeros(ng,1);
for st=1:nstep
  u=uvals(st);
  for it=1:30
    epl=epl_c; epq=epq_c;             % cada iteracion parte del estado convergido (sin deriva plastica)
    Vv=V0.*repelem(1-dv,64); K=sparse(I,Jj,Vv,ng,ng);
    Fpl=zeros(ng,1);
    for ee=1:NE, Fpl(Dof(ee,:))=Fpl(Dof(ee,:))+(1-dv(ee))*Vole(ee)*(Bc{ee}'*(D0*epl(ee,:)')); end
    U=zeros(ng,1); U(drvd)=drvdir*u; R=Fpl-K*U; U(free)=K(free,free)\R(free);
    dold=dv;
    for ee=1:NE
      ft=ftE(ee); w1=0.8*GF/ft; wu=3.6*GF/ft; wl=2*GF/ft;
      sb=D0*(Bc{ee}*U(Dof(ee,:)')-epl(ee,:)');
      savg=(sb(1)+sb(2))/2; rad=sqrt(((sb(1)-sb(2))/2)^2+sb(3)^2); s1=savg+rad;
      th=0.5*atan2(2*sb(3), sb(1)-sb(2));
      if s1>ft
        if isnan(firstcrack), firstcrack=u; end
        c=cos(th); s2=sin(th); m=[c*c; s2*s2; 2*c*s2]; dl2=(s1-ft)/(m'*D0*m);
        if dl2>0, epl(ee,:)=epl(ee,:)+(dl2*m)'; epq(ee)=epq(ee)+dl2; end
      end
      w=epq(ee)*he(ee);
      if law==1, fac=max(0,1-w/wl);
      elseif w<w1, fac=1-(2/3)*w/w1; else fac=max(0,(1/3)*(1-(w-w1)/(wu-w1))); end
      db=min(0.99,1-fac);
      dv(ee)=(dv_c(ee)+(dts/visc)*db)/(1+dts/visc);
    end
    if max(abs(dv-dold))<1e-3, break; end
  end
  epl_c=epl; epq_c=epq; dv_c=dv;
  Rf=K*U-Fpl; PD(st+1,:)=[u, sum(Rf(drvd))];
end
end
function dN=shp(xi,et)
dN=0.25*[-(1-et) (1-et) (1+et) -(1+et); -(1-xi) -(1+xi) (1+xi) (1-xi)];
end
function B=Bm(dNx)
B=zeros(3,8);
for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
end
