function F = frontier_points(mu, S, C, n)
% Minimum-variance portfolios on a grid of target returns between GMV return and max return
N = numel(mu); opt = optimoptions('quadprog','Display','off');
wg = solve_gmv(S,C);  lo = mu'*wg;
wm = linprog(-mu,C.A,C.b,C.Aeq,C.beq,C.lb,C.ub,optimoptions('linprog','Display','off')); hi = mu'*wm;
F = zeros(n,2);
for i = 1:n
    t = lo + (hi-lo)*(i-1)/(n-1);
    w = quadprog(2*S,zeros(N,1),C.A,C.b,[C.Aeq; mu'],[C.beq; t],C.lb,C.ub,[],opt);
    F(i,:) = [t, sqrt(w'*S*w)];
end
end
