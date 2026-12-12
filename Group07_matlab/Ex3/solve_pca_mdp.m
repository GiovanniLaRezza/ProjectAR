function w = solve_pca_mdp(S, C, q1max, nstart, seed)
% SOLVE_PCA_MDP Solves the PCA-aware Most Diversified Portfolio (MDP) problem.
% Maximizes the portfolio Diversification Ratio (w'*sigma / sqrt(w'*S*w))
% subject to the linear and bound constraints in C and a nonlinear upper
% bound on the variance share attributable to the first principal component
% of S (q1(w) <= q1max), using multi-start SQP optimization.
N = size(S,1);  
rng(seed,'twister');  
sg = sqrt(diag(S));
[V,L] = eig(S); 
[lam,ix] = sort(diag(L),'descend'); 
v1 = V(:,ix(1)); 
l1 = lam(1);
obj = @(w) -(w'*sg)/sqrt(w'*S*w);
nl = @(w) pc1_nonlcon(w, S, v1, l1, q1max);
opt = optimoptions('fmincon','Algorithm','sqp','Display','off','MaxIterations',2000,'MaxFunctionEvaluations',1e5,'OptimalityTolerance',1e-12,'StepTolerance',1e-14,'ConstraintTolerance',1e-10);
best = inf;
w = [];

for s = 1:nstart
    w0 = feasible_start(C, N);
    [x,fv,ef] = fmincon(obj,w0,C.A,C.b,C.Aeq,C.beq,C.lb,C.ub,nl,opt);
    if ef>0 && fv<best, best = fv; w = x; end
end

if isempty(w), error('solve_pca_mdp:NoFeasibleSolution', 'No feasible solution found.'); end

w = max(w,0); 
w = w/sum(w);
end


function [c, ceq] = pc1_nonlcon(w, S, v1, l1, q1max)
% PC1_NONLCON Evaluates the nonlinear PC1 variance-share constraint.
% Computes the inequality residual c(w) = q1(w) - q1max <= 0, where
% q1(w) = l1 * (v1'*w)^2 / (w'*S*w) is the share of total portfolio variance
% explained by the first principal component (v1, l1).
c = l1 * (v1' * w)^2 / (w' * S * w) - q1max;
ceq = [];
end