% ENSAYO REAL digitalizado: Gregoire, Rojas-Solano, Pijaudier-Cabot (2013), Int. J. Numer. Anal. Meth. Geomech. 37(10):1434-1452.
% Probeta Dn=200 mm, tramo 500 mm, espesor 50 mm, entalla 0.2 Dn = 40 mm, E=37 GPa, nu=0.21, ft=3.9 MPa, fc=42.3 MPa.
% Datos: marcadores 'measured data' de la Fig. 2 de COMSOL 'Cracking of a Notched Beam' (PDF VECTORIAL: coordenadas exactas, ejes calibrados
% con las lineas de rejilla). Incertidumbre de digitalizacion ~ +-0.002 mm en CMOD y +-0.02 kN en P. La dispersion del ENSAYO
% (una probeta?) no se conoce: no se declara.
cm=[0.00001 0.00501 0.01001 0.01501 0.02001 0.02501 0.03001 0.03501 0.04001 0.04501 0.05001 0.05501 0.06001 0.06501 0.07001 0.07501 0.08001 0.08501 0.09001 0.09501 0.10001 0.10501 0.11001 0.11501 0.12001 0.12501 0.13000 0.13501 0.14001 0.14501 0.15001 0.15501 0.16001 0.16501 0.17001 0.17501 0.18001 0.18501 0.19001 0.19501 0.20001 0.20500 0.21001 0.21501 0.22001 0.22501 0.23000 0.23500 0.24001 0.24501 0.25000 0.25500 0.26001 0.26500 0.27000 0.27501 0.28001 0.28500 0.29001 0.29501 0.30000];
P =[-0.00023 1.90985 3.72987 5.28994 6.41996 7.11001 7.52001 7.67001 7.67001 7.56999 7.44005 6.99998 6.51003 6.19000 5.92996 5.68998 5.17991 4.64988 4.37994 4.13991 3.90990 3.70985 3.51986 3.32988 3.14987 2.97987 2.86990 2.74986 2.63988 2.54986 2.44984 2.34987 2.25985 2.16984 2.08983 1.98986 1.90985 1.81984 1.73983 1.65982 1.58982 1.51982 1.44982 1.39983 1.33984 1.28980 1.23982 1.18983 1.14980 1.10982 1.06979 1.03982 0.99979 0.96982 0.93980 0.90978 0.87981 0.84978 0.82982 0.79980 0.77978];
cmf=linspace(0,cm(end),400); Pf=makima(cm,P,cmf);      % Akima modificada
[Pm,im]=max(P); fprintf('Pico medido: %.2f kN a CMOD %.3f mm (%d puntos)\n',Pm,cm(im),numel(cm));
figure; hold on; grid on;
plot(cmf,Pf,'-','Color',[0.1 0.3 0.8],'LineWidth',1.5);
plot(cm,P,'o','MarkerSize',4,'Color',[0.8 0.05 0.05]);
cur=plot(cm(im),P(im),'o','MarkerSize',9,'MarkerFaceColor',[1 0.7 0],'Color',[0 0 0]);   % cursor virtual
txt=text(cm(im),P(im),'','BackgroundColor',[.08 .08 .12],'Color','w','FontSize',9,'Margin',4,'VerticalAlignment','bottom','Visible','off');
legend('Akima (makima)','medido digitalizado','cursor virtual'); xlabel('CMOD (mm)'); ylabel('Carga (kN)');
title('Ensayo Gregoire et al. 2013, probeta Dn=200 mm, entalla 40 mm');
set(gcf,'UserData',{cmf,Pf,cur,txt,gca});
set(gcf,'WindowButtonMotionFcn',@(f,e) cur_move(f));
function cur_move(f)
D=get(f,'UserData'); cmf=D{1}; Pf=D{2}; ax=D{5};
cp=get(ax,'CurrentPoint'); px=cp(1,1); xl=get(ax,'XLim'); yl=get(ax,'YLim'); py=cp(1,2);
if px<xl(1)||px>xl(2)||py<yl(1)||py>yl(2), set(D{4},'Visible','off'); return; end
py=makima(cmf,Pf,px);
set(D{3},'XData',px,'YData',py);
set(D{4},'Position',[px py 0],'String',sprintf('CMOD = %.3f mm  P = %.2f kN',px,py),'Visible','on');
end
