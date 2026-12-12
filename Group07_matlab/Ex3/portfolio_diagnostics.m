function d = portfolio_diagnostics(w, mu, S, D)
% PORT_DIAG Computes ex-ante risk, concentration, sector, and PCA diagnostics.
% Evaluates a portfolio weight vector w against expected returns mu,
% covariance matrix S, and asset-class masks in struct D, returning a struct
% with expected return, volatility, max weight, HHI, effective number of
% holdings (Neff), Diversification Ratio (DR), asset-class weights, and
% variance shares across principal components (q, PC1 share q1, top-3 share q3).
w = w(:); 
vol = sqrt(w'*S*w); 
d.ExpRet = mu'*w; 
d.Vol = vol; 
d.MaxW = max(w);
d.HHI = sum(w.^2); 
d.Neff = 1/d.HHI; 
d.DR = (w'*sqrt(diag(S)))/vol;
d.Eq = D.EQ'*w; 
d.GB = D.GB'*w; 
d.Cr = D.CR'*w; 
d.RA = D.RA'*w;
[V,L] = eig(S); 
[lam,ix] = sort(diag(L),'descend'); 
V = V(:,ix);
q = lam.*(V'*w).^2/(w'*S*w);  
d.q = q; 
d.q1 = q(1); 
d.q3 = sum(q(1:3));
end
