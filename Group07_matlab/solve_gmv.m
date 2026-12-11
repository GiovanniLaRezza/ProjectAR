function w = solve_gmv(S, C)
N = size(S,1);
opt = optimoptions('quadprog','Display','off');
w = quadprog(2*S,zeros(N,1),C.A,C.b,C.Aeq,C.beq,C.lb,C.ub,[],opt);
end
