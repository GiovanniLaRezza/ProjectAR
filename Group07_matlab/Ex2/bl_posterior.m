
function [muBL, SigmaBL, postViews, info] = bl_posterior( ...
    Sigma, wRef, P, Q, c, tau, marketRiskPremium)

% BL_POSTERIOR computes the Black-Litterman posterior expected returns
% and predictive covariance by combining the equilibrium prior with
% investor views and their uncertainty.
%
% Inputs:
%   Sigma             - Annualized covariance matrix (N x N)
%   wRef              - Reference portfolio weights (N x 1)
%   P                 - Pick matrix of investor views (K x N)
%   Q                 - View targets (K x 1)
%   c                 - View uncertainty scaling factors (K elements)
%   tau               - Prior uncertainty parameter
%   marketRiskPremium - Annual market risk premium
%
% Outputs:
%   muBL              - Posterior expected excess returns (N x 1)
%   SigmaBL           - Posterior predictive covariance (N x N)
%   postViews         - Posterior values of the views (K x 1)
%   info              - Structure containing model diagnostics


% Equilibrium prior

marketVariance = wRef' * Sigma * wRef;

assert(marketVariance > 0, 'Invalid reference variance.');

lambda = marketRiskPremium / marketVariance;
piEq = lambda * Sigma * wRef;

assert(abs(wRef' * piEq - marketRiskPremium) < 1e-10, ...
    'Invalid equilibrium prior.');


% View uncertainty

K = size(P,1);

assert(numel(c) == K, ...
    'Each view must have an uncertainty factor.');

assert(all(c > 0) && tau > 0, ...
    'Uncertainty parameters must be positive.');

Omega = zeros(K);

for k = 1:K
    pk = P(k,:);
    viewVariance = pk * Sigma * pk';
    Omega(k,k) = c(k) * tau * viewVariance;
end

assert(all(diag(Omega) > 0), ...
    'View variances must be positive.');


% Posterior expected returns

priorCov = tau * Sigma;

priorViews = P * piEq;
viewSurprise = Q - priorViews;

viewCov = P * priorCov * P' + Omega;

returnAdjustment = priorCov * P' * ...
    (viewCov \ viewSurprise);

muBL = piEq + returnAdjustment;


% Posterior uncertainty of the mean estimate

uncertaintyReduction = priorCov * P' * ...
    (viewCov \ (P * priorCov));

M = priorCov - uncertaintyReduction;
M = (M + M') / 2;


% Posterior predictive covariance

SigmaBL = Sigma + M;
SigmaBL = (SigmaBL + SigmaBL') / 2;


% Posterior values of the views

postViews = P * muBL;


% Model diagnostics

info.lambda = lambda;
info.marketVariance = marketVariance;
info.piEq = piEq;
info.Omega = Omega;
info.priorCov = priorCov;
info.priorViews = priorViews;
info.viewSurprise = viewSurprise;
info.returnAdjustment = returnAdjustment;
info.M = M;

end
