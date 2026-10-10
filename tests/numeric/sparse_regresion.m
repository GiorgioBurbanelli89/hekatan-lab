% Regresion de sparse (CSR) en Hekatan Lab. Mismo .m en MATLAB R2017a: debe imprimir 8 x "OK".
K = sparse([1 2 3],[1 2 3],[1 2 3],3,3);
okf = {'FALLO','OK'};
chk = @(nombre, cond) fprintf('%s: %s\n', nombre, okf{1+(cond>0)}); % se imprime OK/FALLO abajo
r = -K*[1;1;1];                                   chk('-K*v (antes daba ceros)', abs(sum(r)+6) < 1e-12);
N = -K;                                           chk('-K sigue sparse', issparse(N) && full(N(3,3)) == -3);
A = K + 0.5*speye(3);                             chk('K+c*speye sparse', issparse(A) && abs(full(A(2,2))-2.5) < 1e-12);
x = A\[5;9;17];                                   chk('solve con K+c*speye', norm(full(A)*x-[5;9;17]) < 1e-12);
C = (K - speye(3))/2;                             chk('(K-I)/2', abs(full(C(3,3))-1) < 1e-12 && issparse(C));
M = speye(3); M(2,3) = 7;                         chk('M(i,j)=v sobre speye', full(M(2,3)) == 7 && full(M(1,1)) == 1);
chk('sum/trace/diag de speye', sum(sum(speye(4))) == 4 && trace(speye(4)) == 4 && isequal(diag(speye(3))', [1 1 1]));
T = sparse([1 1 2],[1 1 2],[1 2 5],2,2);          chk('sparse(i,j,v) suma duplicados', full(T(1,1)) == 3 && full(T(2,2)) == 5 && nnz(T) == 2);
