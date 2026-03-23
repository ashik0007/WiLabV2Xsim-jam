%% STEP 3: Run Attack Scenario (x=0.9)
% This runs the harshest attack case where Eve blocks 90% of CSRs

clear; clc;
fprintf('=== STEP 3: Run Attack Scenario (x=0.9) ===\n\n');

addpath(genpath('.'));

% Same config as benign, but with attack enabled
fprintf('Configuration:\n');
fprintf('  [Same as benign, but...]\n');
fprintf('  Attack: ENABLED (x=0.9)\n');
fprintf('  Eve blocks 90%% of candidate CSRs\n\n');

fprintf('Running simulation...\n');
fprintf('(This will take 2-5 minutes)\n\n');

tic;

try
    WiLabV2Xsim('Highway3GPP.cfg', ...
        'simulationTime', 20, ...
        'rho', 100, ...
        'beaconSizeBytes', 150, ...
        'MCS_NR', 4, ...
        'SCS_NR', 15, ...
        'sizeSubchannel', 10, ...
        'probResKeep', 0.4, ...
        'powerThresholdAutonomous', -126, ...
        'raw', 300, ...
        'mode5G', 1, ...
        'BRAlgorithm', 18, ...
        'attackEnabled', true, ...
        'attackFraction', 0.9, ...
        'seed', 1);

    simTime = toc;
    fprintf('\n✓ Simulation completed in %.1f seconds\n\n', simTime);

    % Load the AoI results
    fprintf('Loading AoI results...\n');
    aoiFiles = dir('Output/aoi_results_*.mat');
    if ~isempty(aoiFiles)
        [~, newest] = max([aoiFiles.datenum]);
        loaded = load(fullfile('Output', aoiFiles(newest).name));

        fprintf('\n=== ATTACK SCENARIO RESULTS (x=0.9) ===\n');
        fprintf('Average AoI: %.2f ms\n', loaded.aoiResults.avgAoI);
        fprintf('95th percentile AoI: %.2f ms\n', loaded.aoiResults.aoi_95pct);
        fprintf('99th percentile AoI: %.2f ms\n', loaded.aoiResults.aoi_99pct);
        fprintf('\nViolation Probabilities:\n');
        fprintf('  FCW (θ=100ms): %.4f\n', loaded.aoiResults.pViolation_FCW);
        fprintf('  EBW (θ=100ms): %.4f\n', loaded.aoiResults.pViolation_EBW);
        fprintf('  LCW (θ=200ms): %.4f\n', loaded.aoiResults.pViolation_LCW);
        fprintf('\nSafety Level Reliability (W=2s):\n');
        fprintf('  FCW SLR: %.4f (%.2f%%)\n', loaded.aoiResults.slr_FCW, loaded.aoiResults.slr_FCW*100);
        fprintf('  EBW SLR: %.4f (%.2f%%)\n', loaded.aoiResults.slr_EBW, loaded.aoiResults.slr_EBW*100);
        fprintf('  LCW SLR: %.4f (%.2f%%)\n', loaded.aoiResults.slr_LCW, loaded.aoiResults.slr_LCW*100);
        fprintf('\nTime-in-Violation:\n');
        fprintf('  Mean TiV: %.2f ms\n', loaded.aoiResults.tiv_mean);
        fprintf('  Max TiV: %.2f ms\n', loaded.aoiResults.tiv_max);

        % Save for comparison later
        save('attack_results.mat', 'loaded');
        fprintf('\n✓ Results saved to attack_results.mat\n');

        % Compare with analytical
        fprintf('\n=== ANALYTICAL MODEL COMPARISON ===\n');
        aoiAnalytical = computeAnalyticalAoI(0.9, 1.0, 0.85, 100, 5, 15, 0.4);
        error_pct = abs(loaded.aoiResults.avgAoI - aoiAnalytical) / aoiAnalytical * 100;
        fprintf('Analytical (Eq. 11): %.2f ms\n', aoiAnalytical);
        fprintf('Simulation: %.2f ms\n', loaded.aoiResults.avgAoI);
        fprintf('Error: %.2f%%\n', error_pct);
        if error_pct <= 10
            fprintf('✓ Within 10%% tolerance\n');
        else
            fprintf('⚠ Error exceeds 10%% - may need to tune φ parameter\n');
        end

    else
        fprintf('✗ ERROR: No AoI results file found!\n');
    end

catch ME
    fprintf('\n✗ SIMULATION FAILED:\n');
    fprintf('Error: %s\n', ME.message);
    fprintf('\nTroubleshooting:\n');
    fprintf('1. Check paths are correct\n');
    fprintf('2. Try running step1_verify_setup.m first\n');
end

fprintf('\n=== NEXT STEP ===\n');
fprintf('Run step4_compare_results.m to see benign vs attack side-by-side\n');
