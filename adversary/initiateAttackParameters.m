function [simParams, varargin] = initiateAttackParameters(simParams, fileCfg, varargin)
% initiateAttackParameters - Initialize adversarial attack parameters
%
% Uses addNewParam to support config file and command-line parameter parsing,
% consistent with the rest of the WiLabV2Xsim parameter framework.

fprintf('\n===== Attack Parameters =====\n');

% [attackEnabled]
[simParams, varargin] = addNewParam(simParams, 'attackEnabled', false, ...
    'Enable adversarial attack', 'bool', fileCfg, varargin{1});

% [attackFraction]
[simParams, varargin] = addNewParam(simParams, 'attackFraction', 0, ...
    'Fraction of CSRs blocked by Eve (x)', 'double', fileCfg, varargin{1});
if simParams.attackFraction < 0 || simParams.attackFraction > 1
    error('Error: "simParams.attackFraction" must be between 0 and 1');
end

% [attackRAW]
[simParams, varargin] = addNewParam(simParams, 'attackRAW', 300, ...
    'Eve effective awareness range (m)', 'double', fileCfg, varargin{1});

fprintf('=============================\n\n');

end
