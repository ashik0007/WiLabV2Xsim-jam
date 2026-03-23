function reproduce_ICC_plots(resultsDir)
% reproduce_ICC_plots - Generate all ICC paper reproduction figures
%
% Input:
%   resultsDir - directory containing aoi_results_*.mat files
%                (default: 'Output')

if nargin < 1
    resultsDir = 'Output';
end

% Load all AoI result files
aoiFiles = dir(fullfile(resultsDir, 'aoi_results_*.mat'));
if isempty(aoiFiles)
    error('No AoI result files found in %s', resultsDir);
end

fprintf('Found %d AoI result files\n', length(aoiFiles));

% Organize results by attack fraction
results = struct();
for i = 1:length(aoiFiles)
    loaded = load(fullfile(resultsDir, aoiFiles(i).name));
    if isfield(loaded, 'aoiResults') && isfield(loaded, 'simParams')
        if isfield(loaded.simParams, 'attackFraction')
            x = loaded.simParams.attackFraction;
        else
            x = 0;
        end
        xStr = sprintf('x%d', round(x * 100));
        if ~isfield(results, xStr)
            results.(xStr).avgAoI = [];
            results.(xStr).slr_FCW = [];
            results.(xStr).x = x;
        end
        results.(xStr).avgAoI(end+1) = loaded.aoiResults.avgAoI;
        results.(xStr).slr_FCW(end+1) = loaded.aoiResults.slr_FCW;
    end
end

% Extract sorted attack fractions
fields = fieldnames(results);
attackFractions = zeros(length(fields), 1);
avgAoI_mean = zeros(length(fields), 1);
avgAoI_ci = zeros(length(fields), 1);
slr_mean = zeros(length(fields), 1);

for i = 1:length(fields)
    attackFractions(i) = results.(fields{i}).x;
    vals = results.(fields{i}).avgAoI;
    avgAoI_mean(i) = mean(vals);
    avgAoI_ci(i) = 1.96 * std(vals) / sqrt(length(vals));
    slr_mean(i) = mean(results.(fields{i}).slr_FCW);
end

[attackFractions, sortIdx] = sort(attackFractions);
avgAoI_mean = avgAoI_mean(sortIdx);
avgAoI_ci = avgAoI_ci(sortIdx);
slr_mean = slr_mean(sortIdx);

% Analytical model
Gamma = 100; Psch = 1.0; phi = 0.85; Rmin = 5; Rmax = 15; Pkeep = 0.4;
avgAoI_an = zeros(size(attackFractions));
for i = 1:length(attackFractions)
    avgAoI_an(i) = computeAnalyticalAoI(attackFractions(i), Psch, phi, Gamma, Rmin, Rmax, Pkeep);
end

%% Plot Fig 3a: Avg AoI vs x
figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
errorbar(attackFractions, avgAoI_mean, avgAoI_ci, '-o', 'LineWidth', 1.2, ...
    'MarkerSize', 5, 'DisplayName', 'Simulation');
hold on;
plot(attackFractions, avgAoI_an, '--s', 'LineWidth', 1.2, ...
    'MarkerSize', 5, 'DisplayName', 'Analytical (Eq. 11)');
xlabel('Attack Fraction (x)', 'FontSize', 9);
ylabel('Average AoI (ms)', 'FontSize', 9);
legend('Location', 'northwest', 'FontSize', 7);
grid on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(gcf, fullfile(resultsDir, 'ICC_Fig3a_AvgAoI.fig'));
print(gcf, fullfile(resultsDir, 'ICC_Fig3a_AvgAoI'), '-dpng', '-r300');
fprintf('Generated: ICC_Fig3a_AvgAoI\n');

%% Plot SLR bar chart
figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
bar(attackFractions, slr_mean * 100);
xlabel('Attack Fraction (x)', 'FontSize', 9);
ylabel('FCW SLR (%)', 'FontSize', 9);
grid on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(gcf, fullfile(resultsDir, 'ICC_TableII_SLR.fig'));
print(gcf, fullfile(resultsDir, 'ICC_TableII_SLR'), '-dpng', '-r300');
fprintf('Generated: ICC_TableII_SLR\n');

%% Pass/Fail Report
fprintf('\n=== ICC Reproduction Report ===\n');
maxError = max(abs(avgAoI_mean - avgAoI_an) ./ avgAoI_an * 100);
fprintf('Fig 3a: MAX AN-SM ERROR = %.1f%%  [%s]\n', maxError, iff(maxError <= 10, 'PASS', 'FAIL'));
fprintf('FCW SLR @ x=0.9: %.2f%%  [target 84.68%% +/-5pp]\n', slr_mean(end) * 100);
fprintf('================================\n');

end

function s = iff(cond, trueStr, falseStr)
    if cond
        s = trueStr;
    else
        s = falseStr;
    end
end
