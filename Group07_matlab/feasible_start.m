function w0 = feasible_start(C, N)
% random feasible point: project a Dirichlet-like draw on the constraint set
z = -log(rand(N,1)); z = z/sum(z);
opt = optimoptions('quadprog','Display','off');
w0 = quadprog(2*eye(N),-2*z,C.A,C.b,C.Aeq,C.beq,C.lb,C.ub,[],opt);
end
