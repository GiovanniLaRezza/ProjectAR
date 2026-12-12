function m = perf_metrics(r)
% r: daily simple returns. CAGR-based Sharpe with rf = 0; Calmar = CAGR/|MDD|.
r = r(:); 
wealth = cumprod(1+r); 
yrs = numel(r)/252;
m.CAGR = wealth(end)^(1/yrs) - 1;  
m.Vol = std(r)*sqrt(252);
m.Sharpe = m.CAGR/m.Vol;
wl = [1; wealth]; 
m.MaxDD = min(wl./cummax(wl) - 1);  
m.Calmar = m.CAGR/abs(m.MaxDD);
end
