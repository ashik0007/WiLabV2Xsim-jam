function configs = config_extended_adversary()
% config_extended_adversary - Configs for burst/targeted/ramp attack sweeps
%
% Returns a cell array of parameter sets for extended adversary experiments.

baseParams = config_ICC_baseline();
baseParams = [baseParams, {'attackEnabled', true, 'attackFraction', 0.8}];

configs = {};

% Burst pattern sweep
burstPatterns = {'periodic', 'burst', 'adaptive'};
for i = 1:length(burstPatterns)
    configs{end+1} = [baseParams, { ...
        'eve_burst_pattern', burstPatterns{i}, ...
        'eve_burst_B', 5, ...
        'eve_burst_Widle', 50 ...
    }]; %#ok<AGROW>
end

% Resource strategy sweep
strategies = {'random', 'targeted', 'sweeping'};
for i = 1:length(strategies)
    configs{end+1} = [baseParams, { ...
        'eve_resource_strategy', strategies{i}, ...
        'eve_targeted_K', 25 ...
    }]; %#ok<AGROW>
end

% Ramp mode sweep
rampModes = {'constant', 'step', 'gradual'};
for i = 1:length(rampModes)
    configs{end+1} = [baseParams, { ...
        'eve_ramp_mode', rampModes{i}, ...
        'eve_x_low', 0.2, ...
        'eve_x_high', 0.9, ...
        'eve_ramp_T', 5000 ...
    }]; %#ok<AGROW>
end

end
