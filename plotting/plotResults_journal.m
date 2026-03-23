%% plotResults_journal.m
% Publication-quality figure generation for IEEE TVT journal paper
% Generates all figures from the journal extension of the ICC paper

function plotResults_journal(resultsFile)
% plotResults_journal - Generate all journal figures
%
% Input:
%   resultsFile - path to .mat file containing results struct array
%                 (or 'demo' to use synthetic data for layout testing)

if nargin < 1 || strcmp(resultsFile, 'demo')
    fprintf('Demo mode: generating figures with synthetic data\n');
    generateDemoFigures();
    return;
end

loaded = load(resultsFile);
if isfield(loaded, 'allResults')
    allResults = loaded.allResults;
else
    error('Results file must contain allResults struct');
end

% TODO: Extract data from allResults and generate each figure
fprintf('Full journal figure generation not yet implemented.\n');
fprintf('Use plotResults_journal(''demo'') for layout testing.\n');

end

function generateDemoFigures()
% Generate demo figures with synthetic data to test layout and formatting

attackFractions = [0, 0.5, 0.8, 0.9];
lineStyles = {'-o', '--s', ':^', '-.d'};

%% Figure 1: Avg AoI vs x — AN + SM
avgAoI_sim = [155, 175, 205, 230];
avgAoI_an = [152, 172, 200, 225];

fig1 = figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
plot(attackFractions, avgAoI_sim, '-o', 'LineWidth', 1.2, 'MarkerSize', 5, 'DisplayName', 'Simulation');
hold on;
plot(attackFractions, avgAoI_an, '--s', 'LineWidth', 1.2, 'MarkerSize', 5, 'DisplayName', 'Analytical');
xlabel('Attack Fraction (x)', 'FontSize', 9);
ylabel('Average AoI (ms)', 'FontSize', 9);
legend('Location', 'northwest', 'FontSize', 7);
grid on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(fig1, 'Fig1_AvgAoI_vs_x.fig');
print(fig1, 'Fig1_AvgAoI_vs_x', '-dpng', '-r300');

%% Figure 2: Hazard window analysis
W_values = 0:0.01:3;
fig2 = figure('Units', 'inches', 'Position', [0 0 7 2.8]);
appNames = {'FCW (\theta=100ms)', 'EBW (\theta=100ms)', 'LCW (\theta=200ms)'};
for iApp = 1:3
    subplot(1, 3, iApp);
    for iAtk = 1:4
        scaleFactor = 0.3 + 0.2 * attackFractions(iAtk);
        hazProb = 1 - exp(-scaleFactor * W_values);
        plot(W_values, hazProb, lineStyles{iAtk}, 'LineWidth', 1.0, 'MarkerSize', 3, ...
            'MarkerIndices', 1:30:length(W_values), ...
            'DisplayName', sprintf('x=%.1f', attackFractions(iAtk)));
        hold on;
    end
    xlabel('Hazard Window (s)', 'FontSize', 9);
    ylabel('P[AoI Violation]', 'FontSize', 9);
    title(appNames{iApp}, 'FontSize', 9);
    legend('Location', 'southeast', 'FontSize', 6);
    grid on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 7);
end
saveas(fig2, 'Fig2_HazardWindow.fig');
print(fig2, 'Fig2_HazardWindow', '-dpng', '-r300');

%% Figure 3: 95th/99th percentile AoI vs x
fig3 = figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
aoi_95 = [200, 250, 320, 380];
aoi_99 = [280, 350, 450, 530];
plot(attackFractions, aoi_95, '-o', 'LineWidth', 1.2, 'DisplayName', '95th pct');
hold on;
plot(attackFractions, aoi_99, '--s', 'LineWidth', 1.2, 'DisplayName', '99th pct');
xlabel('Attack Fraction (x)', 'FontSize', 9);
ylabel('AoI Percentile (ms)', 'FontSize', 9);
legend('Location', 'northwest', 'FontSize', 7);
grid on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(fig3, 'Fig3_AoIPercentile.fig');
print(fig3, 'Fig3_AoIPercentile', '-dpng', '-r300');

%% Figure 4: Mean TiV vs x
fig4 = figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
tiv_FCW = [5, 15, 35, 55];
tiv_EBW = [5, 15, 35, 55];
tiv_LCW = [2, 8, 20, 35];
plot(attackFractions, tiv_FCW, '-o', 'LineWidth', 1.2, 'DisplayName', 'FCW');
hold on;
plot(attackFractions, tiv_EBW, '--s', 'LineWidth', 1.2, 'DisplayName', 'EBW');
plot(attackFractions, tiv_LCW, ':^', 'LineWidth', 1.2, 'DisplayName', 'LCW');
xlabel('Attack Fraction (x)', 'FontSize', 9);
ylabel('Mean TiV (ms)', 'FontSize', 9);
legend('Location', 'northwest', 'FontSize', 7);
grid on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(fig4, 'Fig4_MeanTiV.fig');
print(fig4, 'Fig4_MeanTiV', '-dpng', '-r300');

%% Figure 6: Defense comparison bar chart
fig6 = figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
defenseNames = {'None', 'D1', 'D2', 'D3', 'D4', 'D3+D4'};
avgAoI_defense = [230, 195, 200, 190, 175, 170];
bar(avgAoI_defense);
set(gca, 'XTickLabel', defenseNames, 'FontSize', 7);
xlabel('Defense Strategy', 'FontSize', 9);
ylabel('Average AoI (ms) at x=0.9', 'FontSize', 9);
grid on;
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(fig6, 'Fig6_DefenseComparison.fig');
print(fig6, 'Fig6_DefenseComparison', '-dpng', '-r300');

%% Figure 7: MDP policy heatmap
fig7 = figure('Units', 'inches', 'Position', [0 0 3.5 2.8]);
% Synthetic policy
pi_demo = ones(25, 21);
pi_demo(15:end, :) = 2;
pi_demo(20:end, 10:end) = 3;
imagesc(pi_demo);
colorbar;
colormap([0.2 0.6 1.0; 1.0 0.8 0.2; 1.0 0.3 0.3]);
xlabel('Consecutive Failures', 'FontSize', 9);
ylabel('AoI Bin', 'FontSize', 9);
title('MDP Policy \pi^*', 'FontSize', 9);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);
saveas(fig7, 'Fig7_MDPpolicy.fig');
print(fig7, 'Fig7_MDPpolicy', '-dpng', '-r300');

fprintf('Demo figures generated successfully.\n');
end
