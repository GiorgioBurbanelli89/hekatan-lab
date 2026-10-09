E=30000; nu=0.2; ft=3.33; GF=0.124; t=50;
for h=[10 5 2.5]
  nx=round(200/h); ny=round(50/h); xs3=linspace(0,200,nx+1); ys3=linspace(0,50,ny+1);
  nid3=@(i,j) (j-1)*(nx+1)+i; XY3=zeros((nx+1)*(ny+1),2);
  for j=1:ny+1, for i=1:nx+1, XY3(nid3(i,j),:)=[xs3(i) ys3(j)]; end; end
  e3=zeros(nx*ny,4); ftE3=ft*ones(nx*ny,1); k=0;
  for j=1:ny, for i=1:nx, k=k+1; e3(k,:)=[nid3(i,j) nid3(i+1,j) nid3(i+1,j+1) nid3(i,j+1)]; if abs((xs3(i)+xs3(i+1))/2-100)<h/2+1e-9, ftE3(k)=0.95*ft; end; end; end
  fix3=[]; for j=1:ny+1, fix3=[fix3; 2*nid3(1,j)-1]; end; fix3=[fix3; 2*nid3(1,1)];
  drv3=[]; for j=1:ny+1, drv3=[drv3; 2*nid3(nx+1,j)-1]; end
  us3=[linspace(0.002,0.03,28) linspace(0.032,0.6,120)];
  [PD3,dv3]=lazo_dano2(XY3,e3,t,E,nu,ftE3,GF,2,fix3,drv3,1,us3,[]);
  Pt=PD3(:,2); ut=PD3(:,1); Wtot=trapz(ut,Pt); Uel=0.5*Pt(end)^2/(E*50*50/200);
  Gd=(Wtot-Uel)/(50*t);
  printf('PELDANO 3 (barra a traccion, h=%.1f mm): pico = %.0f N (ft*A=%.0f) | G disipada = %.3f N/mm (GF=%.3f) -> %.1f %% | elementos con d>0.5: %d\n',h,max(Pt),ft*50*t,Gd,GF,100*(Gd/GF-1),sum(dv3>0.5));
end
