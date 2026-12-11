function w = solve_maxsharpe(mu, S, C)
% Charnes-Cooper: min y'Sy  s.t. mu'y=1, sum(y)=k, lb*k<=y<=cap*k, group constraints scaled by k
N = numel(mu);
H = blkdiag(2*S, 0);  f = zeros(N+1,1);
Aeq = [mu(:)' 0; ones(1,N) -1];   beq = [1; 0];
A = [C.A, -C.b];   b = zeros(size(C.A,1),1);       % A*y <= b*k
A = [A; eye(N), -C.ub];  b = [b; zeros(N,1)];     % y <= cap*k
lb = zeros(N+1,1);  ub = inf(N+1,1);
opt = optimoptions('quadprog','Display','off');
x = quadprog(H,f,A,b,Aeq,beq,lb,ub,[],opt);
w = x(1:N)/x(end);  w = max(w,0);  w = w/sum(w);
end
