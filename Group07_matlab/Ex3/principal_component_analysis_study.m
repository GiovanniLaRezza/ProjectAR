function results = principal_component_analysis_study(S, W, n_pcs)
% PRINCIPAL_COMPONENT_ANALYSIS_STUDY Performs PCA risk diagnostics on portfolios.
% Decomposes the covariance matrix S into its ordered principal components,
% plots the eigenvalue variance-explained spectrum, and computes and visualizes
% each portfolio's PC exposures (w'*v_k), PC1 risk share q1(w), and cumulative
% top-3 PC risk share (q1 + q2 + q3) for every weight vector stored in struct W.
%
% Inputs:
%   S     - NxN covariance matrix (Estimation Period)
%   W     - struct where each field is an Nx1 portfolio weight vector
%   n_pcs - (optional) number of leading PCs to display in the exposure plot (default: N)

N = size(S, 1);
if nargin < 3 || isempty(n_pcs)
    n_pcs = min(N, 5);
end

% 1. Eigendecomposition sorted in descending order
[V, L] = eig(S);
[lam, ix] = sort(diag(L), 'descend');
V = V(:, ix);

% Fix eigenvector sign convention (largest-magnitude loading positive) for clean comparison
for k = 1:N
    [~, max_idx] = max(abs(V(:, k)));
    if V(max_idx, k) < 0
        V(:, k) = -V(:, k);
    end
end

var_explained = lam / sum(lam);
cum_var_explained = cumsum(var_explained);

% 2. Extract portfolio names and compute PC exposures and variance shares
p_names = fieldnames(W);
M = numel(p_names);

exposures = zeros(N, M);   
risk_shares = zeros(N, M); 
q1_share = zeros(1, M);
top3_share = zeros(1, M);

for i = 1:M
    w = W.(p_names{i})(:);
    port_var = w' * S * w;
    exp_i = V' * w;
    q_i = (lam .* (exp_i.^2)) / port_var;
    
    exposures(:, i) = exp_i;
    risk_shares(:, i) = q_i;
    q1_share(i) = q_i(1);
    top3_share(i) = sum(q_i(1:min(3, N)));
end

% Store summary table in output struct
results.lambda = lam;
results.V = V;
results.var_explained = var_explained;
results.exposures = array2table(exposures, 'VariableNames', p_names, ...
    'RowNames', compose('PC%d', 1:N));
results.risk_shares = array2table(risk_shares, 'VariableNames', p_names, ...
    'RowNames', compose('PC%d', 1:N));
results.summary = table(p_names, q1_share', top3_share', ...
    'VariableNames', {'Portfolio', 'PC1_RiskShare', 'Top3_PC_RiskShare'});

disp(results.summary);

% 3. Visualization
figure('Name', 'PCA Portfolio Risk Study', 'Color', 'w', 'Position', [100, 100, 1150, 420]);

% Subplot 1: Eigenvalue spectrum (variance explained by each PC)
subplot(1, 3, 1);
yyaxis left
bar(1:N, 100 * var_explained, 0.6, 'FaceColor', [0.2 0.45 0.7]);
ylabel('Individual Variance Explained (%)');
ylim([0, 105]);

yyaxis right
plot(1:N, 100 * cum_var_explained, '-o', 'LineWidth', 1.8, 'Color', [0.85 0.33 0.1]);
ylabel('Cumulative Variance (%)');
ylim([0, 105]);

title('Covariance Eigenvalue Spectrum');
xlabel('Principal Component');
xticks(1:N);
grid on;

% Subplot 2: Portfolio exposures (w' * v_k) to the first n_pcs components
subplot(1, 3, 2);
bar(1:n_pcs, exposures(1:n_pcs, :), 'grouped');
title(sprintf('PC Exposures (First %d PCs)', n_pcs));
xlabel('Principal Component');
ylabel('Exposure (w^T v_k)');
xticks(1:n_pcs);
xticklabels(compose('PC%d', 1:n_pcs));
legend(strrep(p_names, '_', '\_'), 'Location', 'best');
grid on;

% Subplot 3: PC1 Risk Share vs Top-3 Cumulative Risk Share
subplot(1, 3, 3);
bar_data = 100 * [q1_share; top3_share]';
b = bar(bar_data, 'grouped');
b(1).FaceColor = [0.2 0.45 0.7];
b(2).FaceColor = [0.3 0.7 0.5];
yline(45, '--r', '45% PC1 Cap', 'LineWidth', 1.2, 'LabelHorizontalAlignment', 'left');
title('Latent Risk Concentration');
ylabel('Share of Portfolio Variance (%)');
xticklabels(strrep(p_names, '_', '\_'));
xtickangle(20);
ylim([0, 105]);
legend({'PC1 Risk Share (q_1)', 'Top-3 PC Risk Share (q_1+q_2+q_3)'}, 'Location', 'best');
grid on;

end