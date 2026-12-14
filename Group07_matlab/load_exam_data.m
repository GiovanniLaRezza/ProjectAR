function D = load_exam_data(dataDir)
    % Loads prices, mapping and BL reference weights; builds returns and period masks.
    if nargin<1, dataDir = '.'; end
    P = readtable(fullfile(dataDir,'Exam_Asset_Prices.xlsx'));
    M = readtable(fullfile(dataDir,'Exam_Asset_Mapping.xlsx'));
    Rw = readtable(fullfile(dataDir,'BL_Reference_Weights_B.xlsx'));
    dates = P{:,1};  if ~isdatetime(dates), dates = datetime(dates); end
    assets = P.Properties.VariableNames(2:end);
    px = P{:,2:end};
    [~,ia] = ismember(assets, M.Asset);            group = M.Group(ia);
    [~,ir] = ismember(assets, Rw.Asset);           wref  = Rw.ReferenceWeight(ir);
    ret = px(2:end,:)./px(1:end-1,:) - 1;           % simple returns on the FULL series
    rd  = dates(2:end);                             % each return dated at its ending date
    D.assets = assets; D.group = group; D.wref = wref(:); D.N = numel(assets);
    D.ret = ret; D.rd = rd; D.px = px; D.dates = dates;
    D.est = rd>=datetime(2010,1,4) & rd<=datetime(2019,12,30);
    D.eva = rd>=datetime(2020,1,6) & rd<=datetime(2023,12,29);
    D.Rest = ret(D.est,:); D.Reva = ret(D.eva,:); D.T = size(D.Rest,1);
    D.mu  = mean(D.Rest,1)'*252;  D.Sigma = cov(D.Rest)*252;
    g = @(name) double(strcmp(group,name))';        % row indicator vectors
    D.EQ = g('Equity')'; D.GB = g('Government Bonds')'; D.CR = g('Credit')'; D.RA = g('Real Assets')';
end
