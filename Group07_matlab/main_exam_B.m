%% Computational Finance - Asset Management - Exam 2026/27 - Version B - Group 07
% Run from a folder containing the exam input .xlsx files. Requires Optimization Toolbox
% (quadprog, fmincon, linprog). Produces all static weights of Exercises 1-3, the E4 dynamic weights,
% diagnostics/performance tables and CSV exports. Python reference weights are compared at the end.
clear; clc;
addpath('Ex3');
D = load_exam_data('.');  N = D.N;  S = D.Sigma;  mu = D.mu;  A = D.assets;
EQ=D.EQ; GB=D.GB; CR=D.CR; RA=D.RA;
W = struct();                                           % portfolio library

%% ---------------- Exercise 1 ----------------
C1a = build_constraints(0.30, mk_spec(ones(N,1),[],[]));            % fully invested, long-only, cap 30%
spec1b = [mk_spec(EQ,0.40,[]), mk_spec(CR,0.10,0.30), mk_spec(GB,[],0.35), mk_spec(RA,0.15,[])];
C1b = build_constraints(0.20, spec1b);
W.E1_GMV_BASE            = solve_gmv(S, C1a);
W.E1_MAXSHARPE_BASE      = solve_maxsharpe(mu, S, C1a);
W.E1_MAXSHARPE_MANDATE   = solve_maxsharpe(mu, S, C1b);
F1a = frontier_points(mu,S,C1a,60);  F1b = frontier_points(mu,S,C1b,60);
% 1c bootstrap: 100 samples of daily returns with replacement, rng(2026,'twister')
rng(2026,'twister');  nB = 100;  Wb = zeros(nB,N);
for b = 1:nB
    idx = randi(D.T, D.T, 1);  Rb = D.Rest(idx,:);
    Wb(b,:) = solve_maxsharpe(mean(Rb,1)'*252, cov(Rb)*252, C1b)';
end
W.E1_MAXSHARPE_RESAMPLED = mean(Wb,1)';

%% ---------------- Exercise 2 (Black-Litterman) ----------------
tau = 1/D.T;  mrp = 0.05;
p1 = zeros(1,N); p1(strcmp(A,'Equity_A')) = 1;
p2 = zeros(1,N); p2(strcmp(A,'Equity_D')) = 1; p2(strcmp(A,'Equity_C')) = -1;
p3 = CR'/sum(CR) - GB'/sum(GB);
P = [p1; p2; p3];  Q = [0.06; 0.015; 0.011];
spec2 = [mk_spec(EQ,0.40,[]), mk_spec(CR,[],0.30), mk_spec(RA,0.10,[])];
C2 = build_constraints(0.25, spec2);
[muB, SpB, pvB]   = bl_posterior(S, D.wref, P, Q, [1 1 1],    tau, mrp);
[muH, SpH, pvH]   = bl_posterior(S, D.wref, P, Q, [1 1 0.25], tau, mrp);
W.E2_BL_BASE     = solve_maxsharpe(muB, SpB, C2);
W.E2_BL_HIGHCONF = solve_maxsharpe(muH, SpH, C2);

%% ---------------- Exercise 3 (PCA-Aware Diversification) ----------------
% Common mandate: fully invested, long-only, max weight 22.5%, EQ 35-60%, CR <= 30%, RA >= 10%
spec3 = [mk_spec(EQ, 0.35, 0.60), mk_spec(CR, [], 0.30), mk_spec(RA, 0.10, [])];
C3    = build_constraints(0.225, spec3);

% 3a: Baseline portfolios (GMV, MDP, constrained ERC) and PCA structure
W.E3_GMV = solve_gmv(S, C3);
W.E3_MDP = solve_maxsharpe(sqrt(diag(S)), S, C3);
W.E3_ERC = solve_erc(S, C3, 30, 1);

W3_base = struct('E3_GMV', W.E3_GMV, 'E3_MDP', W.E3_MDP, 'E3_ERC', W.E3_ERC);

% 3b: PCA-aware MDP with PC1 variance-share cap q1(w) <= 45%
W.E3_PCA_MDP = solve_pca_mdp(S, C3, 0.45, 60, 1);
plot_portfolio_weights(W.E3_PCA_MDP, D, 'E3_PCA_MDP Portfolio Allocation', 0.225);

% 3c: Full Exercise 3 PCA comparison (MDP vs PCA-aware MDP vs ERC)
W3_comp = struct('E3_MDP', W.E3_MDP, 'E3_ERC', W.E3_ERC, 'E3_GMW', W.E3_GMV);
pca_res_3c = principal_component_analysis_study(S, W3_comp);

plot_portfolio_weights(W, D, 'Comparison Portfolio Allocation', 0.225);

%% ---------------- Performance & Diagnostics Summary Table ----------------
ids  = fieldnames(W);
rows = cell(numel(ids), 21);

for i = 1:numel(ids)
    w  = W.(ids{i});
    d  = portfolio_diagnostics(w, mu, S, D);
    me = perf_metrics(D.Rest * w);   % Estimation-period performance
    mv = perf_metrics(D.Reva * w);   % Evaluation-period performance
    
    rows(i, :) = {ids{i}, d.ExpRet, d.Vol, d.MaxW, d.HHI, d.Neff, d.DR, ...
                  d.Eq, d.GB, d.Cr, d.RA, d.q1, d.q3, ...
                  me.CAGR, me.Sharpe, me.MaxDD, ...
                  mv.CAGR, mv.Vol, mv.Sharpe, mv.MaxDD, mv.Calmar};
end

var_names = {'ID', 'ExpRet', 'Vol', 'MaxW', 'HHI', 'Neff', 'DR', ...
             'Eq', 'GB', 'Cr', 'RA', 'q1', 'q3', ...
             'E_CAGR', 'E_Sharpe', 'E_MaxDD', ...
             'V_CAGR', 'V_Vol', 'V_Sharpe', 'V_MaxDD', 'V_Calmar'};

Tdiag = cell2table(rows, 'VariableNames', var_names);
disp(Tdiag);

%% ---------------- Exercise 4 (dynamic strategy, frozen rules in strategy_weights.m) ----------------
[rG, rN, Wtab, turn] = backtest_strategy(D, 0.001);
inS = D.rd <= datetime(2023,12,29);
fprintf('E4 gross: '); disp(perf_metrics(rG(inS)));  fprintf('E4 net: '); disp(perf_metrics(rN(inS)));
rEW = D.ret*ones(N,1)/N;  fprintf('EW (daily rebalanced): '); disp(perf_metrics(rEW));
fprintf('Mean monthly turnover: %.4f\n', mean(turn,'omitnan'));

%% ---------------- Exports ----------------
Tstat = table();
for i = 1:numel(ids)
    t = table(repmat(string(ids{i}),N,1), string(A(:)), W.(ids{i}), 'VariableNames',{'Portfolio_ID','Asset','Weight'});
    Tstat = [Tstat; t]; %#ok<AGROW>
end
writetable(Tstat,'static_weights_matlab.csv');
K = height(Wtab);  Tdyn = table();
for k = 1:K
    t = table(repmat(Wtab.Formation_Date(k),N,1), repmat(Wtab.Effective_From(k),N,1), string(A(:)), Wtab.W(k,:)', ...
        'VariableNames',{'Formation_Date','Effective_From','Asset','Weight'});
    Tdyn = [Tdyn; t]; %#ok<AGROW>
end
writetable(Tdyn,'dynamic_weights_matlab.csv');

%% ---------------- Check vs reference workbook (if present) ----------------
if isfile('Group07_Weights.xlsx')
    Sref = readtable('Group07_Weights.xlsx','Sheet','STATIC_WEIGHTS');
    for i = 1:numel(ids)
        m = strcmp(Sref.Portfolio_ID, ids{i});  [~,ix] = ismember(A, Sref.Asset(m));
        wr = Sref.Weight(m);  wr = wr(ix);
        fprintf('%-26s max|w - w_ref| = %.2e\n', ids{i}, max(abs(wr(:)-W.(ids{i}))));
    end
end
