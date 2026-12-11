function w = solve_pca_mdp(S, C, q1max, nstart, seed)
% max Diversification Ratio s.t. mandate and PC1 variance share q1(w) <= q1max
N = size(S,1);  rng(seed,'twister');  sg = sqrt(diag(S));
[V,L] = eig(S); [lam,ix] = sort(diag(L),'descend'); v1 = V(:,ix(1)); l1 = lam(1);
obj = @(w) -(w'*sg)/sqrt(w'*S*w);
nl  = @(w) deal(l1*(v1'*w)^2/(w'*S*w) - q1max, []);
opt = optimoptions('fmincon','Algorithm','sqp','Display','off','MaxIterations',2000,'MaxFunctionEvaluations',1e5,'OptimalityTolerance',1e-12,'StepTolerance',1e-14,'ConstraintTolerance',1e-10);
best = inf; w = [];
for s = 1:nstart
    w0 = feasible_start(C, N);
    [x,fv,ef] = fmincon(obj,w0,C.A,C.b,C.Aeq,C.beq,C.lb,C.ub,nl,opt);
    if ef>0 && fv<best, best = fv; w = x; end
end
w = max(w,0); w = w/sum(w);
end
