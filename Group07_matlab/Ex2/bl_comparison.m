
function results = bl_comparison(data,W,wRef, ...
    muBase,muHigh,SigmaBase,SigmaHigh, ...
    Q,viewsBase,viewsHigh,infoBase,infoHigh)

% BL_COMPARISON compares the reference, classical Maximum Sharpe
% and Black-Litterman portfolios.
%
% Inputs:
%   data                 - Market data structure
%   W                    - Portfolio weight structure
%   wRef                 - Reference weights (N x 1)
%   muBase, muHigh       - Posterior returns (N x 1)
%   SigmaBase, SigmaHigh - Predictive covariances (N x N)
%   Q                    - View targets (K x 1)
%   viewsBase, viewsHigh - Posterior views (K x 1)
%   infoBase, infoHigh   - BL diagnostic structures
%
% Output:
%   results - Structure containing comparison tables and metrics


% Portfolio weights

wBase = W.E2_BL_BASE;
wHigh = W.E2_BL_HIGHCONF;

portfolioNames = [
    "Reference"
    "Classical Max Sharpe"
    "BL Baseline"
    "BL High Confidence"
];

weights = [wRef,W.E1_MAXSHARPE_MANDATE,wBase,wHigh];

nPortfolios = size(weights,2);

activeBase = wBase - wRef;
activeHigh = wHigh - wRef;


% Expected returns

results.returns = table(string(data.assets(:)), ...
    100*infoBase.piEq,100*muBase,100*muHigh, ...
    10000*(muHigh-muBase), ...
    'VariableNames',{'Asset','PriorPct','BLBasePct', ...
    'BLHighPct','ConfidenceEffectBps'});


% Investor views

viewNames = [
    "Equity_A"
    "Equity_D - Equity_C"
    "Credit - Government Bonds"
];

results.views = table(viewNames, ...
    100*infoBase.priorViews,100*Q, ...
    100*viewsBase,100*viewsHigh, ...
    'VariableNames',{'View','PriorPct','TargetPct', ...
    'BLBasePct','BLHighPct'});


% Portfolio allocations and active weights

results.allocations = table(string(data.assets(:)), ...
    100*weights(:,1),100*weights(:,2), ...
    100*wBase,100*wHigh, ...
    100*activeBase,100*activeHigh, ...
    'VariableNames',{'Asset','ReferencePct','ClassicalPct', ...
    'BLBasePct','BLHighPct','ActiveBasePP','ActiveHighPP'});


% Black-Litterman model-implied metrics

retBase = wBase'*muBase;
volBase = sqrt(wBase'*SigmaBase*wBase);

retHigh = wHigh'*muHigh;
volHigh = sqrt(wHigh'*SigmaHigh*wHigh);

results.modelMetrics = [
    retBase, volBase, retBase/volBase;
    retHigh, volHigh, retHigh/volHigh
];


% Construction diagnostics and realized performance

construction = zeros(nPortfolios,10);
estimation = zeros(nPortfolios,5);
evaluation = zeros(nPortfolios,5);

for j = 1:nPortfolios

    w = weights(:,j);

    d = portfolio_diagnostics(w,data.mu,data.Sigma,data);

    construction(j,:) = [d.ExpRet,d.Vol,d.MaxW, ...
        d.HHI,d.Neff,d.DR,d.Eq,d.GB,d.Cr,d.RA];

    mEst = perf_metrics(data.Rest*w);
    mEva = perf_metrics(data.Reva*w);

    estimation(j,:) = [mEst.CAGR,mEst.Vol,mEst.Sharpe, ...
        mEst.MaxDD,mEst.Calmar];

    evaluation(j,:) = [mEva.CAGR,mEva.Vol,mEva.Sharpe, ...
        mEva.MaxDD,mEva.Calmar];

end


% Construction diagnostics table

results.construction = array2table( ...
    construction.*[100 100 100 1 1 1 100 100 100 100], ...
    'VariableNames',{'HistoricalReturnPct','HistoricalVolPct', ...
    'MaxWeightPct','HHI','Neff','DR','EquityPct', ...
    'GovBondPct','CreditPct','RealAssetPct'});

results.construction = addvars(results.construction, ...
    portfolioNames,'Before',1,'NewVariableNames','Portfolio');


% Performance comparison table

performance = [estimation; evaluation];

results.performance = array2table( ...
    performance.*[100 100 1 100 1], ...
    'VariableNames',{'CAGRPct','VolPct','Sharpe', ...
    'MaxDrawdownPct','Calmar'});

period = [repmat("Estimation",nPortfolios,1);
          repmat("Evaluation",nPortfolios,1)];

results.performance = addvars(results.performance, ...
    [portfolioNames;portfolioNames],period, ...
    'Before',1,'NewVariableNames',{'Portfolio','Period'});


% Validate the confidence experiment

tol = 1e-10;

expectedOmega = infoBase.Omega;
expectedOmega(3,3) = 0.25*expectedOmega(3,3);

assert(norm(infoBase.piEq-infoHigh.piEq,inf) < tol, ...
    'Equilibrium prior has changed.');

assert(norm(infoHigh.Omega-expectedOmega,'fro') < tol, ...
    'Unexpected change in view uncertainty.');

assert(abs(Q(3)-viewsHigh(3)) <= ...
       abs(Q(3)-viewsBase(3))+tol, ...
    'The third view did not move towards its target.');

assert(abs(sum(activeBase)) < tol && ...
       abs(sum(activeHigh)) < tol, ...
    'Invalid active weights.');

assert(all(abs(sum(weights,1)-1) < 1e-7), ...
    'Portfolios are not fully invested.');

assert(all(isfinite([construction(:);performance(:)])), ...
    'Invalid comparison metrics.');


% Store portfolio weights and names

results.weights = weights;
results.portfolioNames = portfolioNames;

end
