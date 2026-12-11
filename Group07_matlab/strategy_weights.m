function w = strategy_weights(h)
% E4_STRATEGY (frozen): inverse-volatility risk parity with 12-1 month cross-sectional momentum tilt.
% h: daily simple returns up to and including the Formation_Date (rows) x assets.
% Parameters: vol window 252d, momentum = return over [t-273, t-21], kappa = 0.5, tilt clipped [0.25, 2], cap 35%.
volWin = 252; momWin = 252; skip = 21; kappa = 0.5; clipLo = 0.25; clipHi = 2.0; cap = 0.35;
N = size(h,2);
if size(h,1) < max(volWin, momWin+skip), w = ones(N,1)/N; return; end   % warm-up: equal weight
vol = std(h(end-volWin+1:end,:),0,1)'*sqrt(252);
m   = (prod(1+h(end-(momWin+skip)+1:end-skip,:),1)-1)';
s   = m./vol;  z = (s-mean(s))/std(s,1);               % cross-sectional z-score (population std)
tilt = min(max(1+kappa*z, clipLo), clipHi);
w = tilt./vol;  w = w/sum(w);
for it = 1:50                                            % iterative 35% cap with pro-rata redistribution
    over = w > cap + 1e-12;  if ~any(over), break; end
    ex = sum(w(over)-cap);  w(over) = cap;  fr = ~over;  w(fr) = w(fr) + ex*w(fr)/sum(w(fr));
end
end
