function C = build_constraints(cap, spec)
% spec: struct array with fields ind (Nx1 0/1), lo, hi  ([] = none)
N = numel(spec(1).ind);
C.lb = zeros(N,1); 
C.ub = cap*ones(N,1);
C.Aeq = ones(1,N); 
C.beq = 1; 
C.A = zeros(0,N); 
C.b = zeros(0,1);
C.spec = spec; 
C.cap = cap;
for i = 1:numel(spec)
    if ~isempty(spec(i).lo), C.A(end+1,:) = -spec(i).ind'; C.b(end+1,1) = -spec(i).lo; end
    if ~isempty(spec(i).hi), C.A(end+1,:) =  spec(i).ind'; C.b(end+1,1) =  spec(i).hi; end
end
end
