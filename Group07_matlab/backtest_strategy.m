function [rGross, rNet, Wtab, turn] = backtest_strategy(D, cost)
% Monthly rebalance. Formation = last trading day of month; effective = next trading day (no look-ahead).
% Turnover = sum|w_target - w_drifted| (pre-trade drifted weights); initial entry cost is ignored.
% Wtab: table(Formation_Date, Effective_From, W) with one row per rebalance.
if nargin<2, cost = 0.001; end
R = D.ret; dts = D.rd; [T,N] = size(R);
ym = year(dts)*100 + month(dts);
isEnd = [ym(1:end-1) ~= ym(2:end); true];
formIdx = find(isEnd);  formIdx = formIdx(formIdx < T);       % last obs has no next trading day in-sample
K = numel(formIdx);  Wmat = zeros(K,N);
for k = 1:K, Wmat(k,:) = strategy_weights(R(1:formIdx(k),:))'; end
effIdx = formIdx + 1;
cur = ones(N,1)/N; rGross = zeros(T,1); rNet = zeros(T,1); turn = nan(K,1); k = 1;
for t = 1:T
    c = 0;
    if k <= K && t == effIdx(k)
        wt = Wmat(k,:)';
        if k > 1, turn(k) = sum(abs(wt-cur)); c = cost*turn(k); end
        cur = wt; k = k + 1;
    end
    r = R(t,:)*cur;  rGross(t) = r;  rNet(t) = r - c;  cur = cur.*(1+R(t,:)')/(1+r);
end
Wtab = table(dts(formIdx), dts(effIdx), Wmat, 'VariableNames', {'Formation_Date','Effective_From','W'});
end
