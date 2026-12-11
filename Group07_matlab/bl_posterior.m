function [muBL, SigmaP, postViews] = bl_posterior(S, wref, P, Q, cvec, tau, mrp)
% Black-Litterman: prior pi = delta*S*wref with delta = mrp/(wref'*S*wref); Omega_kk = c_k*tau*p_k*S*p_k'
delta = mrp/(wref'*S*wref); pi_ = delta*S*wref;
K = size(P,1); Om = zeros(K);
for k = 1:K, Om(k,k) = cvec(k)*tau*(P(k,:)*S*P(k,:)'); end
A = inv(tau*S) + P'*(Om\P);  M = inv(A);
muBL = M*(tau*S\pi_ + P'*(Om\Q));
SigmaP = S + M;                       % posterior predictive covariance
postViews = P*muBL;
end
