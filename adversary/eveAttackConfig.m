function simParams = eveAttackConfig(simParams)
% eveAttackConfig - Set default attack parameters if not already set
%
% This function ensures all attack-related fields exist in simParams
% with sensible defaults. Called during initialization.

if ~isfield(simParams, 'attackEnabled')
    simParams.attackEnabled = false;
end

if ~isfield(simParams, 'attackFraction')
    simParams.attackFraction = 0;  % x in {0, 0.5, 0.8, 0.9}
end

if ~isfield(simParams, 'attackRAW')
    simParams.attackRAW = 300;  % Eve's effective range (m), same as R_AW
end

% Extended adversary parameters (Phase 5)
if ~isfield(simParams, 'eve_burst_pattern')
    simParams.eve_burst_pattern = 'periodic';  % 'periodic' | 'burst' | 'adaptive'
end

if ~isfield(simParams, 'eve_burst_B')
    simParams.eve_burst_B = 5;  % consecutive transmissions (burst mode)
end

if ~isfield(simParams, 'eve_burst_Widle')
    simParams.eve_burst_Widle = 50;  % idle interval ms (burst mode)
end

if ~isfield(simParams, 'eve_cbr_threshold')
    simParams.eve_cbr_threshold = 0.6;  % CBR threshold for adaptive mode
end

if ~isfield(simParams, 'eve_resource_strategy')
    simParams.eve_resource_strategy = 'random';  % 'random' | 'targeted' | 'sweeping'
end

if ~isfield(simParams, 'eve_targeted_K')
    simParams.eve_targeted_K = 25;  % top-K% resources (targeted mode)
end

if ~isfield(simParams, 'eve_ramp_mode')
    simParams.eve_ramp_mode = 'constant';  % 'constant' | 'step' | 'gradual'
end

if ~isfield(simParams, 'eve_x_low')
    simParams.eve_x_low = 0.2;  % ramp start value
end

if ~isfield(simParams, 'eve_x_high')
    simParams.eve_x_high = 0.9;  % ramp end value
end

if ~isfield(simParams, 'eve_ramp_T')
    simParams.eve_ramp_T = 5000;  % ramp duration (ms)
end

end
