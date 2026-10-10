function [PD,dv,U,firstcrack]=lazo_dano_e(XY,els,t,E,nu,ftE,GF,law,fixd,drvd,drvdir,uvals,fext,trk)
% Daño ESCALAR a traccion (tipo Rankine/Mazars, Oliver 1990; banda de fisura de Bazant-Oh 1983).
% sigma = (1-d) D eps ; eps_eq = s1(efectiva)/E ; kappa = max(eps_eq) ; abertura w=(kappa-eps0)*h ;
% sigma_nominal = fac(w)*ft  =>  d = 1 - fac*eps0/kappa. Sin plasticidad: no hay deriva por iteracion.
% law: 1 = lineal (wu=2GF/ft) ; 2 = bilineal de Petersson ; 3 = exponencial sigma=ft*exp(-w ft/GF) (area = GF).
% trk = [dofA dofB]: PD(:,3) = U(dofA)-U(dofB) (p.ej. CMOD). fext: fuerza nodal externa (ng x 1) o [].
NE=size(els,1); NN=size(XY,1); ng=2*NN;
D0=E/(1-nu^2)*[1 nu 0; nu 1 0; 0 0 (1-nu)/2];
gp=[-1 -1;1 -1;1 1;-1 1]/sqrt(3);
Bc=cell(NE,1); Ke0=cell(NE,1); Dof=zeros(NE,8); Ae=zeros(NE,1);
for ee=1:NE
  co=XY(els(ee,:),:); Ke=zeros(8); vv=0;
  for q=1:4
    dN=shp(gp(q,1),gp(q,2)); J=dN*co; dJ=abs(det(J)); dNx=J\dN;
    Bq=Bm(dNx); Ke=Ke+Bq'*D0*Bq*dJ*t; vv=vv+dJ;
  end
  dN0=shp(0,0); Bc{ee}=Bm((dN0*co)\dN0); Ke0{ee}=Ke; Ae(ee)=vv;
  dd=zeros(1,8); for a=1:4, dd(2*a-1:2*a)=[2*els(ee,a)-1 2*els(ee,a)]; end; Dof(ee,:)=dd;
end
he=sqrt(Ae);
I=zeros(NE*64,1); Jj=I; V0=I;
for ee=1:NE, dd=Dof(ee,:); Ke=Ke0{ee};
  I((ee-1)*64+1:ee*64)=repmat(dd',8,1); Jj((ee-1)*64+1:ee*64)=reshape(repmat(dd,8,1),[],1); V0((ee-1)*64+1:ee*64)=Ke(:);
end
used=unique(reshape(els,[],1)); usedof=sort([2*used-1; 2*used]);
free=setdiff(usedof,[fixd(:); drvd(:)]);
if isempty(fext), fext=zeros(ng,1); end
eps0=ftE/E; kap_c=eps0; dv=zeros(NE,1); nstep=length(uvals);
PD=zeros(nstep+1,3); firstcrack=NaN; U=zeros(ng,1); roto=false; nok=0;
for st=1:nstep
  u=uvals(st); if roto, break; end
  for it=1:150
    K=sparse(I,Jj,V0.*repelem(1-dv,64),ng,ng);
    U=zeros(ng,1); U(drvd)=drvdir*u; R=fext-K*U;
    try, U(free)=K(free,free)\R(free);
    catch, roto=true; break; end            % la seccion se separo por completo: K singular
    dold=dv; kap=kap_c;
    for ee=1:NE
      ft=ftE(ee); w1=0.8*GF/ft; wu=3.6*GF/ft; wl=2*GF/ft;
      sb=D0*(Bc{ee}*U(Dof(ee,:)'));
      s1=(sb(1)+sb(2))/2+sqrt(((sb(1)-sb(2))/2)^2+sb(3)^2);
      eb=Bc{ee}*U(Dof(ee,:)'); e1=(eb(1)+eb(2))/2+sqrt(((eb(1)-eb(2))/2)^2+(eb(3)/2)^2); kap(ee)=max(kap_c(ee),e1);
      if kap(ee)>eps0(ee)
        if isnan(firstcrack), firstcrack=u; end
        w=(kap(ee)-eps0(ee))*he(ee);
        if law==3, fac=exp(-w*ft/GF);
        elseif law==1, fac=max(0,1-w/wl);
        elseif w<w1, fac=1-(2/3)*w/w1; else fac=max(0,(1/3)*(1-(w-w1)/(wu-w1))); end
        dv(ee)=min(1-1e-9,1-fac*eps0(ee)/kap(ee));
      end
    end
    if max(abs(dv-dold))<1e-4, break; end
  end
  if roto, break; end
  kap_c=kap;
  Rf=K*U; PD(st+1,1:2)=[u, sum(Rf(drvd))]; if nargin>=14 && ~isempty(trk), PD(st+1,3)=U(trk(1))-U(trk(2)); end, nok=st;
end
PD=PD(1:nok+1,:);
end
function dN=shp(xi,et)
dN=0.25*[-(1-et) (1-et) (1+et) -(1+et); -(1-xi) -(1+xi) (1+xi) (1-xi)];
end
function B=Bm(dNx)
B=zeros(3,8);
for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
end
