% corre la hoja en MATLAB R2017a (juez de que el código hace lo que dice) y vuelca los números
viga_bello_1f16;
fprintf('Ec=%.0f ft=%.3f GF=%.4f NE=%d tSP=%.2f s1SP=%.3f chk1=%.2e chk2=%.2e\n',Ec,ft,GF,NE,tSP,s1SP,chk1,chk2);
k = PD(:,3) > 0; Dq = [1 2 5 10 20 50 100]; Dq = Dq(Dq <= max(PD(k,3)));
for q = Dq, fprintf('D=%5.1f  Lab %6.2f  ensayo %6.2f\n', q, interp1(PD(k,3),PD(k,2),q), interp1(De,Pe,q)); end
fprintf('Pmax Lab %.2f a %.1f | agrietados %d | grietas %d | pasos %d | T %.1f s\n',Pmax,PD(ipk,3),ngr,sum(crk),nok,T_calc);
dlmwrite('matlab_PD.csv',PD,'precision','%.6f'); dlmwrite('matlab_dano.csv',[dv th crk],'precision','%.6f'); print(gcf,'matlab_final.png','-dpng','-r110');
