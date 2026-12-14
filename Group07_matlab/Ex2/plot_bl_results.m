
function plot_bl_results(data, resultsBL)

% PLOT_BL_RESULTS visualizes the Black-Litterman model and compares
% the reference, classical and Black-Litterman portfolios.
%
% Inputs:
%   data      - Market data structure
%   resultsBL - Output structure from bl_comparison
%
% Output:
%   Two figures exported as vector PDF files in the figures_BL folder.


% Plot settings

assets = string(data.assets(:));
N = numel(assets);
portfolioNames = resultsBL.portfolioNames;

% Portfolio colors: Reference, Classical, BL Base, BL High
colors = [0.50 0.50 0.50;
          0.75 0.48 0.15;
          0.20 0.40 0.70;
          0.10 0.55 0.43];

outputDir = 'figures_BL';

if ~isfolder(outputDir)
    mkdir(outputDir);
end


%% Figure 1 - Black-Litterman model

fig1 = figure('Name','BL model and active weights', ...
    'Color','w','Position',[100 100 1250 490]);

tiledlayout(fig1,1,2, ...
    'TileSpacing','compact','Padding','compact');


% Prior and posterior expected returns

nexttile;

r = resultsBL.returns;

b = bar([r.PriorPct,r.BLBasePct,r.BLHighPct]);

returnColors = colors([1 3 4],:);

for j = 1:3
    b(j).FaceColor = returnColors(j,:);
end

set(gca,'XTick',1:N,'XTickLabel',assets, ...
    'TickLabelInterpreter','none');

xtickangle(45);

ylabel('Expected annual return (%)');
title('(a) Prior and posterior returns');

legend('Equilibrium prior','BL Baseline','BL High Confidence', ...
    'Location','northoutside','Interpreter','none');

grid on;
box off;


% Active weights relative to the reference portfolio

nexttile;

a = resultsBL.allocations;

b = bar([a.ActiveBasePP,a.ActiveHighPP]);

b(1).FaceColor = colors(3,:);
b(2).FaceColor = colors(4,:);

set(gca,'XTick',1:N,'XTickLabel',assets, ...
    'TickLabelInterpreter','none');

xtickangle(45);

ylabel('Active weight (pp)');
title('(b) Active weights vs reference');

yline(0,'k-');

legend('BL Baseline','BL High Confidence', ...
    'Location','northoutside');

grid on;
box off;


% Export Figure 1

exportgraphics(fig1,fullfile(outputDir,'BL_model.pdf'), ...
    'ContentType','vector');


%% Figure 2 - Framework comparison

fig2 = figure('Name','BL framework comparison', ...
    'Color','w','Position',[100 100 1250 490]);

tiledlayout(fig2,1,2, ...
    'TileSpacing','compact','Padding','compact');


% Asset class allocation

nexttile;

c = resultsBL.construction;

groupWeights = [c.EquityPct, ...
                c.GovBondPct, ...
                c.CreditPct, ...
                c.RealAssetPct];

groupColors = [0.25 0.45 0.70;
               0.63 0.68 0.75;
               0.20 0.60 0.45;
               0.75 0.55 0.25];

b = bar(groupWeights,'stacked');

for j = 1:4
    b(j).FaceColor = groupColors(j,:);
end

set(gca,'XTick',1:4, ...
    'XTickLabel',{'Reference','Classical','BL Base','BL High'});

ylabel('Portfolio weight (%)');
ylim([0 100]);

title('(a) Asset class allocation');

legend('Equity','Government Bonds','Credit','Real Assets', ...
    'Location','northoutside','NumColumns',2);

grid on;
box off;


% Evaluation-period cumulative wealth

nexttile;

% Fixed target weights, daily rebalancing, no transaction costs
portfolioReturns = data.Reva * resultsBL.weights;

wealth = [ones(1,size(portfolioReturns,2));
          cumprod(1+portfolioReturns,1)];

% Evaluation-period dates
firstEva = find(data.eva,1,'first');
wealthDates = [data.dates(firstEva); data.rd(data.eva)];

hold on;

for j = 1:size(wealth,2)

    plot(wealthDates,wealth(:,j), ...
        'LineWidth',1.5,'Color',colors(j,:));

end

hold off;

ylabel('Cumulative wealth (initial value = 1)');
xlabel('Date');

title('(b) Evaluation-period cumulative wealth');

legend(portfolioNames,'Location','northoutside', ...
    'NumColumns',2,'Interpreter','none');

grid on;
box off;


% Export Figure 2

exportgraphics(fig2,fullfile(outputDir,'BL_comparison.pdf'), ...
    'ContentType','vector');

end
