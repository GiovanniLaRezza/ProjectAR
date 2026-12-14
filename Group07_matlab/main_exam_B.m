
%% Computational Finance - Asset Management
% Exam 2026/27 - Version B - Group 07
% Run from a folder containing the exam input .xlsx files.
% Requires Optimization Toolbox (quadprog, fmincon, linprog).

clear;
clc;
close all;

addpath('Ex3');

%% Load data

data = load_exam_data('.');

N = data.N;
T = data.T;

assetNames = data.assets;

% Annualized historical moments
Sigma = data.Sigma;
muHist = data.mu;

% Asset class indicators
isEquity = data.EQ;
isGovBond = data.GB;
isCredit = data.CR;
isRealAsset = data.RA;

% Portfolio library
W = struct();


%% Exercise 1

C1a = build_constraints(0.30, ...
    mk_spec(ones(N,1),[],[]));

spec1b = [mk_spec(isEquity,0.40,[]), ...
          mk_spec(isCredit,0.10,0.30), ...
          mk_spec(isGovBond,[],0.35), ...
          mk_spec(isRealAsset,0.15,[])];

C1b = build_constraints(0.20, spec1b);

W.E1_GMV_BASE = solve_gmv(Sigma, C1a);

W.E1_MAXSHARPE_BASE = solve_maxsharpe(muHist, Sigma, C1a);

W.E1_MAXSHARPE_MANDATE = solve_maxsharpe(muHist, Sigma, C1b);

F1a = frontier_points(muHist, Sigma, C1a, 60);
F1b = frontier_points(muHist, Sigma, C1b, 60);

% 1c: Bootstrap resampling
rng(2026,'twister');

nB = 100;
Wb = zeros(nB,N);

for b = 1:nB

    idx = randi(T,T,1);
    Rb = data.Rest(idx,:);

    Wb(b,:) = solve_maxsharpe( ...
        mean(Rb,1)'*252, cov(Rb)*252, C1b)';

end

W.E1_MAXSHARPE_RESAMPLED = mean(Wb,1)';



%% Exercise 2 - Black-Litterman

% Model parameters
wRef = data.wref;
marketRiskPremium = 0.05;
tau = 1/T;

% Asset indices
idxEquityA = find(strcmp(assetNames,'Equity_A'));
idxEquityC = find(strcmp(assetNames,'Equity_C'));
idxEquityD = find(strcmp(assetNames,'Equity_D'));

% View 1: Equity_A expected excess return of 6%
p1 = zeros(1,N);
p1(idxEquityA) = 1;

% View 2: Equity_D outperforms Equity_C by 1.5 pp
p2 = zeros(1,N);
p2(idxEquityD) = 1;
p2(idxEquityC) = -1;

% View 3: Credit outperforms Government Bonds by 1.10 pp
p3 = isCredit'/sum(isCredit) - isGovBond'/sum(isGovBond);

% Pick matrix and view targets
P = [p1; p2; p3];
Q = [0.06; 0.015; 0.011];

% Investment mandate
specBL = [mk_spec(isEquity,0.40,[]), ...
          mk_spec(isCredit,[],0.30), ...
          mk_spec(isRealAsset,0.10,[])];

constraintsBL = build_constraints(0.25,specBL);

% 2a: Baseline Black-Litterman
cBase = [1 1 1];

[muBase, SigmaBase, viewsBase, infoBase] = bl_posterior( ...
    Sigma,wRef,P,Q,cBase,tau,marketRiskPremium);

W.E2_BL_BASE = solve_maxsharpe( ...
    muBase,SigmaBase,constraintsBL);

% 2b: Higher confidence in the third view
cHigh = [1 1 0.25];

[muHigh, SigmaHigh, viewsHigh, infoHigh] = bl_posterior( ...
    Sigma,wRef,P,Q,cHigh,tau,marketRiskPremium);

W.E2_BL_HIGHCONF = solve_maxsharpe( ...
    muHigh,SigmaHigh,constraintsBL);

% 2c: Framework comparison
resultsBL = bl_comparison(data,W,wRef, ...
    muBase,muHigh,SigmaBase,SigmaHigh, ...
    Q,viewsBase,viewsHigh,infoBase,infoHigh);

% Black-Litterman graphical analysis
plot_bl_results(data, resultsBL);

%% Exercise 3 - PCA-Aware Diversification

% Common investment mandate
spec3 = [mk_spec(isEquity,0.35,0.60), ...
         mk_spec(isCredit,[],0.30), ...
         mk_spec(isRealAsset,0.10,[])];

C3 = build_constraints(0.225, spec3);

% 3a: Baseline portfolios and PCA structure
W.E3_GMV = solve_gmv(Sigma, C3);

W.E3_MDP = solve_maxsharpe(sqrt(diag(Sigma)), Sigma, C3);

W.E3_ERC = solve_erc(Sigma, C3, 30, 1);

W3_base = struct('E3_GMV', W.E3_GMV, ...
                 'E3_MDP', W.E3_MDP, ...
                 'E3_ERC', W.E3_ERC);

% 3b: PCA-aware MDP with PC1 variance-share cap
W.E3_PCA_MDP = solve_pca_mdp(Sigma, C3, 0.45, 60, 1);

plot_portfolio_weights(W.E3_PCA_MDP, data, ...
    'E3_PCA_MDP Portfolio Allocation', 0.225);

% 3c: PCA portfolio comparison
W3_comp = struct('E3_MDP', W.E3_MDP, ...
                 'E3_ERC', W.E3_ERC, ...
                 'E3_GMW', W.E3_GMV);

pca_res_3c = principal_component_analysis_study( ...
    Sigma, W3_comp);

plot_portfolio_weights(W, data, ...
    'Comparison Portfolio Allocation', 0.225);


%% Performance & Diagnostics Summary Table

ids = fieldnames(W);
rows = cell(numel(ids),21);

for i = 1:numel(ids)

    w = W.(ids{i});

    d = portfolio_diagnostics(w, muHist, Sigma, data);

    % Estimation and evaluation-period performance
    me = perf_metrics(data.Rest*w);
    mv = perf_metrics(data.Reva*w);

    rows(i,:) = {ids{i}, ...
                 d.ExpRet, d.Vol, d.MaxW, d.HHI, ...
                 d.Neff, d.DR, d.Eq, d.GB, ...
                 d.Cr, d.RA, d.q1, d.q3, ...
                 me.CAGR, me.Sharpe, me.MaxDD, ...
                 mv.CAGR, mv.Vol, mv.Sharpe, ...
                 mv.MaxDD, mv.Calmar};

end

var_names = {'ID','ExpRet','Vol','MaxW','HHI', ...
             'Neff','DR','Eq','GB','Cr','RA', ...
             'q1','q3','E_CAGR','E_Sharpe','E_MaxDD', ...
             'V_CAGR','V_Vol','V_Sharpe','V_MaxDD', ...
             'V_Calmar'};

Tdiag = cell2table(rows, 'VariableNames', var_names);

disp(Tdiag);


%% Exercise 4 - Dynamic Strategy

[rG, rN, Wtab, turn] = backtest_strategy(data, 0.001);

inS = data.rd <= datetime(2023,12,29);

fprintf('E4 gross: ');
disp(perf_metrics(rG(inS)));

fprintf('E4 net: ');
disp(perf_metrics(rN(inS)));

rEW = data.ret*ones(N,1)/N;

fprintf('EW (daily rebalanced): ');
disp(perf_metrics(rEW));

fprintf('Mean monthly turnover: %.4f\n', mean(turn,'omitnan'));


%% Exports

% Static portfolio weights
Tstat = table();

for i = 1:numel(ids)

    t = table(repmat(string(ids{i}),N,1), ...
              string(assetNames(:)), ...
              W.(ids{i}), ...
              'VariableNames', ...
              {'Portfolio_ID','Asset','Weight'});

    Tstat = [Tstat; t]; %#ok<AGROW>

end

writetable(Tstat,'static_weights_matlab.csv');

% Dynamic strategy weights
K = height(Wtab);
Tdyn = table();

for k = 1:K

    t = table(repmat(Wtab.Formation_Date(k),N,1), ...
              repmat(Wtab.Effective_From(k),N,1), ...
              string(assetNames(:)), ...
              Wtab.W(k,:)', ...
              'VariableNames', ...
              {'Formation_Date','Effective_From','Asset','Weight'});

    Tdyn = [Tdyn; t]; %#ok<AGROW>

end

writetable(Tdyn,'dynamic_weights_matlab.csv');


%% Check vs reference workbook

if isfile('Group07_Weights.xlsx')

    Sref = readtable('Group07_Weights.xlsx', ...
        'Sheet','STATIC_WEIGHTS');

    for i = 1:numel(ids)

        m = strcmp(Sref.Portfolio_ID,ids{i});

        [~,ix] = ismember(assetNames,Sref.Asset(m));

        wr = Sref.Weight(m);
        wr = wr(ix);

        fprintf('%-26s max|w - w_ref| = %.2e\n', ...
            ids{i},max(abs(wr(:)-W.(ids{i}))));

    end

end
