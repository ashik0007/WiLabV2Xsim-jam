%% runAllExperiments.m
% Master experiment script for the IEEE TVT journal paper
% Runs all experiments across attack levels, defense configurations,
% and extended adversary models.
%
% Usage: runAllExperiments  (from MATLAB command window)

clear; clc; close all;

fprintf('========================================\n');
fprintf('  WiLabV2Xsim-jam: Full Experiment Suite\n');
fprintf('========================================\n\n');

%% Experiment Parameters
attackFractions = [0, 0.5, 0.8, 0.9];
seeds = [1, 2, 3, 4, 5];
simulationTime = 30;  % seconds (increase to 60-120 for final results)

% ICC Table I baseline
baseParams = { ...
    'simulationTime', simulationTime, ...
    'rho', 100, ...
    'beaconSizeBytes', 150, ...
    'MCS_NR', 4, ...
    'SCS_NR', 15, ...
    'sizeSubchannel', 10, ...
    'probResKeep', 0.4, ...
    'powerThresholdAutonomous', -126, ...
    'raw', 300, ...
    'mode5G', 1, ...
    'BRAlgorithm', 18 ...
};

allResults = struct();
resultIdx = 0;

%% Experiment 1: ICC Reproduction — AoI vs Attack Level
fprintf('\n=== Experiment 1: AoI vs Attack Level ===\n');
for iAtk = 1:length(attackFractions)
    x = attackFractions(iAtk);
    for iSeed = 1:length(seeds)
        s = seeds(iSeed);
        resultIdx = resultIdx + 1;

        if x == 0
            atkParams = {'attackEnabled', false, 'attackFraction', 0};
        else
            atkParams = {'attackEnabled', true, 'attackFraction', x};
        end

        fprintf('  x=%.2f, seed=%d ... ', x, s);
        try
            WiLabV2Xsim('Highway3GPP.cfg', baseParams{:}, atkParams{:}, 'seed', s);

            % Load results
            outFolder = 'Output';
            aoiFiles = dir(fullfile(outFolder, 'aoi_results_*.mat'));
            if ~isempty(aoiFiles)
                [~, newest] = max([aoiFiles.datenum]);
                loaded = load(fullfile(outFolder, aoiFiles(newest).name));
                allResults(resultIdx).experiment = 'aoi_vs_attack';
                allResults(resultIdx).attackFraction = x;
                allResults(resultIdx).seed = s;
                allResults(resultIdx).aoiResults = loaded.aoiResults;
                fprintf('done (AvgAoI=%.1f)\n', loaded.aoiResults.avgAoI);
            end
        catch ME
            fprintf('ERROR: %s\n', ME.message);
            allResults(resultIdx).experiment = 'aoi_vs_attack';
            allResults(resultIdx).attackFraction = x;
            allResults(resultIdx).seed = s;
            allResults(resultIdx).error = ME.message;
        end
    end
end

%% Experiment 2: AoI vs Vehicle Density (N)
fprintf('\n=== Experiment 2: AoI vs Vehicle Density ===\n');
densities = [50, 75, 100, 125, 150];
for iDens = 1:length(densities)
    rho = densities(iDens);
    for iAtk = 1:length(attackFractions)
        x = attackFractions(iAtk);
        for iSeed = 1:min(3, length(seeds))  % 3 seeds for sweep
            s = seeds(iSeed);
            resultIdx = resultIdx + 1;

            if x == 0
                atkParams = {'attackEnabled', false, 'attackFraction', 0};
            else
                atkParams = {'attackEnabled', true, 'attackFraction', x};
            end

            fprintf('  rho=%d, x=%.2f, seed=%d ... ', rho, x, s);
            try
                WiLabV2Xsim('Highway3GPP.cfg', baseParams{:}, atkParams{:}, 'seed', s, 'rho', rho);

                outFolder = 'Output';
                aoiFiles = dir(fullfile(outFolder, 'aoi_results_*.mat'));
                if ~isempty(aoiFiles)
                    [~, newest] = max([aoiFiles.datenum]);
                    loaded = load(fullfile(outFolder, aoiFiles(newest).name));
                    allResults(resultIdx).experiment = 'aoi_vs_density';
                    allResults(resultIdx).density = rho;
                    allResults(resultIdx).attackFraction = x;
                    allResults(resultIdx).seed = s;
                    allResults(resultIdx).aoiResults = loaded.aoiResults;
                    fprintf('done\n');
                end
            catch ME
                fprintf('ERROR: %s\n', ME.message);
            end
        end
    end
end

%% Experiment 3: AoI vs P_keep
fprintf('\n=== Experiment 3: AoI vs P_keep ===\n');
pkeepValues = [0.0, 0.2, 0.4, 0.6, 0.8];
for iPk = 1:length(pkeepValues)
    pk = pkeepValues(iPk);
    for iAtk = 1:length(attackFractions)
        x = attackFractions(iAtk);
        for iSeed = 1:min(3, length(seeds))
            s = seeds(iSeed);
            resultIdx = resultIdx + 1;

            if x == 0
                atkParams = {'attackEnabled', false, 'attackFraction', 0};
            else
                atkParams = {'attackEnabled', true, 'attackFraction', x};
            end

            fprintf('  Pkeep=%.1f, x=%.2f, seed=%d ... ', pk, x, s);
            try
                WiLabV2Xsim('Highway3GPP.cfg', baseParams{:}, atkParams{:}, 'seed', s, 'probResKeep', pk);

                outFolder = 'Output';
                aoiFiles = dir(fullfile(outFolder, 'aoi_results_*.mat'));
                if ~isempty(aoiFiles)
                    [~, newest] = max([aoiFiles.datenum]);
                    loaded = load(fullfile(outFolder, aoiFiles(newest).name));
                    allResults(resultIdx).experiment = 'aoi_vs_pkeep';
                    allResults(resultIdx).pkeep = pk;
                    allResults(resultIdx).attackFraction = x;
                    allResults(resultIdx).seed = s;
                    allResults(resultIdx).aoiResults = loaded.aoiResults;
                    fprintf('done\n');
                end
            catch ME
                fprintf('ERROR: %s\n', ME.message);
            end
        end
    end
end

%% Save all results
save('allExperimentResults.mat', 'allResults');
fprintf('\n\nAll results saved to allExperimentResults.mat\n');

%% Generate plots
fprintf('\nGenerating publication figures...\n');
try
    plotResults_journal('allExperimentResults.mat');
catch
    fprintf('Full plotting requires all experiments to complete.\n');
    fprintf('Running demo plots instead...\n');
    plotResults_journal('demo');
end

fprintf('\n========================================\n');
fprintf('  Experiment suite complete!\n');
fprintf('========================================\n');
