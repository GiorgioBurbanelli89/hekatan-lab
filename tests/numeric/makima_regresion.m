% makima (Akima modificada). MATLAB R2017a NO la tiene (llego en R2019b): juez = scipy Akima1DInterpolator(method='makima'), 6 decimales.
% Valor de scipy: 4.922101 7.607538 5.659090 3.273518 1.952457 1.031843
x=[0 0.02 0.05 0.09 0.15 0.22 0.3]; y=[0 7.5 7.1 4.4 2.5 1.4 0.8]; xq=[0.01 0.035 0.07 0.12 0.18 0.26];
ym=makima(x,y,xq); yp=interp1(x,y,xq,'pchip');
fprintf('makima:'); fprintf(' %.6f',ym); fprintf('\n');
okf={'FALLO','OK'}; chk=@(nombre,cond) fprintf('%s: %s\n',nombre,okf{cond+1});
chk('makima pasa por los nodos',max(abs(makima(x,y,x)-y))<1e-12);
chk('makima monotona en tramo decreciente',all(diff(makima(x,y,linspace(0.05,0.3,200)))<=1e-12));
chk('makima distinta de pchip',max(abs(ym-yp))>1e-6);
chk('makima = scipy a 6 decimales',max(abs(ym-[4.922101 7.607538 5.659090 3.273518 1.952457 1.031843]))<1e-6);
