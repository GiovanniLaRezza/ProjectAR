
function constraints = build_constraints(maxWeight, spec)

% BUILD_CONSTRAINTS converts an investment mandate into linear
% equality, inequality and individual weight constraints.
%
% Inputs:
%   maxWeight - Maximum individual asset weight
%   spec      - Structure array containing group exposure limits
%
% Output:
%   constraints - Structure containing:
%       lb, ub   - Lower and upper weight bounds
%       Aeq, beq - Equality constraints
%       A, b     - Inequality constraints
%       spec     - Original group specifications
%       cap      - Maximum individual asset weight


% Check the investment mandate

assert(~isempty(spec), ...
    'Group specifications cannot be empty.');

N = numel(spec(1).ind);

assert(isscalar(maxWeight) && maxWeight > 0 && maxWeight <= 1, ...
    'Invalid maximum asset weight.');

assert(N * maxWeight >= 1 - 1e-10, ...
    'Weight cap is incompatible with a fully invested portfolio.');


% Individual weight bounds

constraints.lb = zeros(N,1);
constraints.ub = maxWeight * ones(N,1);


% Fully invested portfolio

constraints.Aeq = ones(1,N);
constraints.beq = 1;


% Group inequality constraints

constraints.A = zeros(0,N);
constraints.b = zeros(0,1);

constraints.spec = spec;
constraints.cap = maxWeight;

for i = 1:numel(spec)

    groupIndicator = spec(i).ind;
    minExposure = spec(i).lo;
    maxExposure = spec(i).hi;

    assert(numel(groupIndicator) == N, ...
        'Invalid group indicator size.');

    % Minimum group exposure
    if ~isempty(minExposure)

        constraints.A(end+1,:) = -groupIndicator';
        constraints.b(end+1,1) = -minExposure;

    end

    % Maximum group exposure
    if ~isempty(maxExposure)

        constraints.A(end+1,:) = groupIndicator';
        constraints.b(end+1,1) = maxExposure;

    end

end

end
