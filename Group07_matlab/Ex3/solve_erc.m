function w = solve_erc(S, C, nstart, seed)
% SOLVE_ERC Solves a constrained Equal Risk Contribution (ERC) optimization problem.
% Minimizes the sum of squared deviations between each asset's relative risk
% contribution and the uniform target 1/N, subject to the linear and bound
% constraints in C, starting from an equal-weight portfolio w0 = 1/N.
N = size(S,1);
rng(seed,'twister');
obj = @(w) 100*sum((w.*(S*w)/(w'*S*w) - 1/N).^2);
opt = optimoptions('fmincon','Algorithm','sqp','Display','off','MaxIterations',2000,'MaxFunctionEvaluations',1e5,'OptimalityTolerance',1e-12,'StepTolerance',1e-14,'ConstraintTolerance',1e-10);
best = inf;
w = [];
for s = 1:nstart
    w0 = feasible_start(C, N);
    [x,fv,ef] = fmincon(obj,w0,C.A,C.b,C.Aeq,C.beq,C.lb,C.ub,[],opt);
    if ef>0 && fv<best, best = fv; w = x; end
end
if isempty(w)
    error('solve_erc:NoFeasibleSolution','fmincon did not converge to a feasible point.');
end
w = max(w,0);
w = w/sum(w);
end