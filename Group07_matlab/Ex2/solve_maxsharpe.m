
function w = solve_maxsharpe(mu, Sigma, constraints)

% SOLVE_MAXSHARPE computes the maximum Sharpe ratio portfolio
% by reformulating the problem as a quadratic program.
%
% Inputs:
%   mu          - Expected excess returns (N x 1)
%   Sigma       - Covariance matrix (N x N)
%   constraints - Portfolio investment constraints
%
% Output:
%   w           - Optimal portfolio weights (N x 1)
%
% Transformation:
%   k = 1 / (mu' * w)
%   y = k * w
%
% The method assumes a fully invested, long-only portfolio
% and the existence of a feasible positive-return allocation.


% Model inputs

mu = mu(:);
N = numel(mu);

assert(isequal(size(Sigma), [N N]), ...
    'Invalid covariance matrix size.');


% Quadratic objective: minimize y' * Sigma * y

H = blkdiag(2 * Sigma, 0);
f = zeros(N+1,1);


% Equality constraints

Aeq = [mu'         0;
       ones(1,N)  -1];

beq = [1; 0];


% Group inequality constraints

A = [constraints.A, -constraints.b];
b = zeros(size(constraints.A,1),1);


% Individual weight caps

A = [A; eye(N), -constraints.ub];
b = [b; zeros(N,1)];


% Bounds on transformed variables

lb = zeros(N+1,1);
ub = inf(N+1,1);


% Solve the quadratic program

options = optimoptions('quadprog','Display','off');

[solution, ~, exitflag] = quadprog( ...
    H, f, A, b, Aeq, beq, lb, ub, [], options);

assert(exitflag > 0 && ~isempty(solution) && ...
       all(isfinite(solution)), ...
       'Maximum Sharpe optimization failed.');


% Recover the original portfolio weights

y = solution(1:N);
k = solution(end);

assert(k > 0, 'Invalid scaling factor.');

w = y / k;


% Remove numerical rounding errors

tol = 1e-7;

assert(all(w >= -tol), ...
    'Materially negative portfolio weights.');

w = max(w,0);
w = w / sum(w);


% Validate portfolio constraints

assert(abs(constraints.Aeq*w - constraints.beq) <= tol, ...
    'Portfolio equality constraint violated.');

assert(all(w >= constraints.lb-tol) && ...
       all(w <= constraints.ub+tol), ...
       'Individual weight bounds violated.');

assert(all(constraints.A*w <= constraints.b+tol), ...
    'Group exposure constraints violated.');

end
