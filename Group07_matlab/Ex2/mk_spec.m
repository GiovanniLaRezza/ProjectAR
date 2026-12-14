
function spec = mk_spec(groupIndicator, minExposure, maxExposure)

% MK_SPEC defines exposure limits for an asset class.
%
% Inputs:
%   groupIndicator - Asset class indicator (N x 1)
%   minExposure    - Minimum group weight ([] if absent)
%   maxExposure    - Maximum group weight ([] if absent)
%
% Output:
%   spec           - Structure containing group constraints

spec = struct('ind', groupIndicator(:), ...
              'lo', minExposure, ...
              'hi', maxExposure);

end
