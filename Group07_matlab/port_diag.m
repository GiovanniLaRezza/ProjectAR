function d = port_diag(w, mu, S, D)
w = w(:); vol = sqrt(w'*S*w); d.ExpRet = mu'*w; d.Vol = vol; d.MaxW = max(w);
d.HHI = sum(w.^2); d.Neff = 1/d.HHI; d.DR = (w'*sqrt(diag(S)))/vol;
d.Eq = D.EQ'*w; d.GB = D.GB'*w; d.Cr = D.CR'*w; d.RA = D.RA'*w;
[V,L] = eig(S); [lam,ix] = sort(diag(L),'descend'); V = V(:,ix);
q = lam.*(V'*w).^2/(w'*S*w);  d.q = q; d.q1 = q(1); d.q3 = sum(q(1:3));
end
