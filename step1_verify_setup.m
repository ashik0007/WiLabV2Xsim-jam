%% STEP 1: Verify MATLAB Setup
% Run this first to make sure the simulator path is configured correctly

clear; clc;
fprintf('=== STEP 1: Verify Setup ===\n\n');

% Add paths
fullPath = fileparts(mfilename('fullpath'));
addpath(genpath(fullPath));
fprintf('✓ Paths added\n');

% Check if key config files exist
configFiles = {
    'configs/config_ICC_baseline.m',
    'adversary/initiateAttackParameters.m',
    'metrics/computeAoIMetrics.m',
    'analytical/computeAnalyticalAoI.m'
};

fprintf('\nChecking for key files:\n');
allExist = true;
for i = 1:length(configFiles)
    if isfile(configFiles{i})
        fprintf('  ✓ %s\n', configFiles{i});
    else
        fprintf('  ✗ MISSING: %s\n', configFiles{i});
        allExist = false;
    end
end

if ~allExist
    error('Some files are missing. Check paths.');
end

% Test that config functions work
fprintf('\nTesting config functions:\n');
try
    baseParams = config_ICC_baseline();
    fprintf('  ✓ config_ICC_baseline: %d parameters\n', length(baseParams)/2);
catch ME
    error('Failed to load config_ICC_baseline: %s', ME.message);
end

% Test analytical function
fprintf('\nTesting analytical model:\n');
try
    aoiTest = computeAnalyticalAoI(0, 1.0, 0.85, 100, 5, 15, 0.4);
    fprintf('  ✓ computeAnalyticalAoI(x=0): %.2f ms\n', aoiTest);
    aoiTest90 = computeAnalyticalAoI(0.9, 1.0, 0.85, 100, 5, 15, 0.4);
    fprintf('  ✓ computeAnalyticalAoI(x=0.9): %.2f ms\n', aoiTest90);
catch ME
    error('Failed to run analytical model: %s', ME.message);
end

fprintf('\n✓✓✓ All checks passed! Ready for simulation. ✓✓✓\n\n');
