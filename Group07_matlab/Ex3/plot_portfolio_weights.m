function plot_portfolio_weights(W, D, title_str, cap)
% PLOT_PORTFOLIO_WEIGHTS Plots portfolio weights colored by asset sector.
% Accepts either a single Nx1 weight vector or a struct W of M weight vectors,
% generating 1 subplot per portfolio in a clean grid layout with shared sector
% colors and an optional horizontal single-asset cap line.
%
% Inputs:
%   W         - Nx1 vector of weights OR struct where each field is an Nx1 weight vector
%   D         - data struct containing assets, EQ, GB, CR, RA
%   title_str - (optional) figure/plot title (default: 'Portfolio Allocation')
%   cap       - (optional) single-asset upper bound (e.g. 0.225); pass [] to omit

if nargin < 3 || isempty(title_str)
    title_str = 'Portfolio Allocation';
end
if nargin < 4
    cap = [];
end

% Normalize input: convert single vector into a 1-field struct
if isstruct(W)
    p_names = fieldnames(W);
    M = numel(p_names);
    W_mat = zeros(numel(D.assets), M);
    for m = 1:M
        W_mat(:, m) = W.(p_names{m})(:);
    end
else
    p_names = {char(title_str)};
    M = 1;
    W_mat = W(:);
end

N = size(W_mat, 1);
W_pct = 100 * W_mat;

sector_names = {'Equity', 'Gov Bonds', 'Credit', 'Real Assets'};
sector_masks = {logical(D.EQ(:)), logical(D.GB(:)), logical(D.CR(:)), logical(D.RA(:))};
sector_colors = [
    0.16 0.44 0.72;  % Equity (Blue)
    0.22 0.65 0.45;  % Gov Bonds (Green)
    0.88 0.48 0.16;  % Credit (Orange)
    0.58 0.36 0.68   % Real Assets (Purple)
];

sectors = strings(N, 1);
bar_colors = repmat([0.5 0.5 0.5], N, 1);
for s = 1:numel(sector_names)
    sectors(sector_masks{s}) = sector_names{s};
    bar_colors(sector_masks{s}, :) = repmat(sector_colors(s, :), sum(sector_masks{s}), 1);
end

labels = strrep(compose("%s (%s)", string(D.assets(:)), sectors), '_', '\_');
y_max = max([max(W_pct, [], 'all'), 100 * cap]) + 5;

% Grid dimensions
ncols = min(2, M);
nrows = ceil(M / ncols);
fig_w = 560 * ncols;
fig_h = 400 * nrows;

figure('Name', char(title_str), 'Color', 'w', 'Position', [100, 100, fig_w, fig_h]);
tl = tiledlayout(nrows, ncols, 'TileSpacing', 'compact', 'Padding', 'compact');
if M > 1
    title(tl, strrep(char(title_str), '_', '\_'), 'FontWeight', 'bold', 'FontSize', 12);
end

for m = 1:M
    nexttile;
    b = bar(W_pct(:, m), 0.6, 'FaceColor', 'flat');
    b.CData = bar_colors;
    hold on;

    if ~isempty(cap)
        yline(100 * cap, '--r', 'LineWidth', 1.2);
    end

    xticks(1:N);
    xticklabels(labels);
    xtickangle(35);
    ylabel('Weight (%)');
    ylim([0, y_max]);
    title(strrep(p_names{m}, '_', '\_'));
    grid on;

    % Add percentage labels above non-zero bars
    xtips = b.XEndPoints;
    ytips = b.YEndPoints;
    for k = 1:N
        if ytips(k) > 0.1
            text(xtips(k), ytips(k) + 0.5, sprintf('%.1f%%', ytips(k)), ...
                'HorizontalAlignment', 'center', 'FontSize', 8);
        end
    end
    hold off;
end

% Shared legend placed at the top of the tiled layout
ax_leg = nexttile(1);
hold(ax_leg, 'on');
h_leg = gobjects(numel(sector_names), 1);
for s = 1:numel(sector_names)
    h_leg(s) = bar(ax_leg, nan, nan, 'FaceColor', sector_colors(s, :), 'EdgeColor', 'none');
end
leg_labels = sector_names;
if ~isempty(cap)
    h_leg(end+1) = yline(ax_leg, nan, '--r', 'LineWidth', 1.2);
    leg_labels{end+1} = sprintf('Max Cap (%.1f%%)', 100 * cap);
end
lgd = legend(ax_leg, h_leg, leg_labels, 'Orientation', 'horizontal');
lgd.Layout.Tile = 'north';
hold(ax_leg, 'off');
end