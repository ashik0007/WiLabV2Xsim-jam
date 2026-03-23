%% STEP 4: Compare Benign vs Attack Results
% This loads and compares the results from step2 and step3

clear; clc;
fprintf('=== STEP 4: Compare Benign vs Attack Results ===\n\n');

% Check if results exist
if ~isfile('benign_results.mat')
    fprintf('✗ ERROR: benign_results.mat not found\n');
    fprintf('Please run step2_run_benign.m first\n');
    return;
end

if ~isfile('attack_results.mat')
    fprintf('✗ ERROR: attack_results.mat not found\n');
    fprintf('Please run step3_run_attack.m first\n');
    return;
end

fprintf('Loading results...\n');
benignData = load('benign_results.mat');
attackData = load('attack_results.mat');

benign = benignData.loaded.aoiResults;
attack = attackData.loaded.aoiResults;

fprintf('\n=== SIDE-BY-SIDE COMPARISON ===\n\n');

% Metrics table
fprintf('METRIC                          BENIGN(x=0)    ATTACK(x=0.9)   CHANGE\n');
fprintf('─────────────────────────────────────────────────────────────────────\n');

% Average AoI
aoiChange = (attack.avgAoI - benign.avgAoI) / benign.avgAoI * 100;
fprintf('Average AoI (ms)              %8.2f        %8.2f       +%.1f%%\n', ...
    benign.avgAoI, attack.avgAoI, aoiChange);

% 95th percentile
aoi95Change = (attack.aoi_95pct - benign.aoi_95pct) / benign.aoi_95pct * 100;
fprintf('95th Percentile AoI (ms)      %8.2f        %8.2f       +%.1f%%\n', ...
    benign.aoi_95pct, attack.aoi_95pct, aoi95Change);

% 99th percentile
aoi99Change = (attack.aoi_99pct - benign.aoi_99pct) / benign.aoi_99pct * 100;
fprintf('99th Percentile AoI (ms)      %8.2f        %8.2f       +%.1f%%\n', ...
    benign.aoi_99pct, attack.aoi_99pct, aoi99Change);

fprintf('\n');

% FCW Violation Probability
fcwChange = (attack.pViolation_FCW - benign.pViolation_FCW) / benign.pViolation_FCW * 100;
fprintf('FCW Violation Prob (θ=100ms)   %8.4f        %8.4f       +%.1f%%\n', ...
    benign.pViolation_FCW, attack.pViolation_FCW, fcwChange);

% EBW Violation Probability
ebwChange = (attack.pViolation_EBW - benign.pViolation_EBW) / benign.pViolation_EBW * 100;
fprintf('EBW Violation Prob (θ=100ms)   %8.4f        %8.4f       +%.1f%%\n', ...
    benign.pViolation_EBW, attack.pViolation_EBW, ebwChange);

% LCW Violation Probability
lcwChange = (attack.pViolation_LCW - benign.pViolation_LCW) / benign.pViolation_LCW * 100;
fprintf('LCW Violation Prob (θ=200ms)   %8.4f        %8.4f       +%.1f%%\n', ...
    benign.pViolation_LCW, attack.pViolation_LCW, lcwChange);

fprintf('\n');

% FCW Safety Level Reliability
fcwSlrChange = attack.slr_FCW - benign.slr_FCW;
fprintf('FCW SLR (W=2s)                %8.4f (%.2f%%)  %8.4f (%.2f%%)  %.2fpp\n', ...
    benign.slr_FCW, benign.slr_FCW*100, ...
    attack.slr_FCW, attack.slr_FCW*100, fcwSlrChange*100);

% EBW Safety Level Reliability
ebwSlrChange = attack.slr_EBW - benign.slr_EBW;
fprintf('EBW SLR (W=2s)                %8.4f (%.2f%%)  %8.4f (%.2f%%)  %.2fpp\n', ...
    benign.slr_EBW, benign.slr_EBW*100, ...
    attack.slr_EBW, attack.slr_EBW*100, ebwSlrChange*100);

% LCW Safety Level Reliability
lcwSlrChange = attack.slr_LCW - benign.slr_LCW;
fprintf('LCW SLR (W=2s)                %8.4f (%.2f%%)  %8.4f (%.2f%%)  %.2fpp\n', ...
    benign.slr_LCW, benign.slr_LCW*100, ...
    attack.slr_LCW, attack.slr_LCW*100, lcwSlrChange*100);

fprintf('\n');

% Time-in-Violation
tivChange = (attack.tiv_mean - benign.tiv_mean) / benign.tiv_mean * 100;
fprintf('Mean Time-in-Violation (ms)   %8.2f        %8.2f       +%.1f%%\n', ...
    benign.tiv_mean, attack.tiv_mean, tivChange);

fprintf('Max Time-in-Violation (ms)    %8.2f        %8.2f       +%.1f%%\n', ...
    benign.tiv_max, attack.tiv_max, (attack.tiv_max - benign.tiv_max) / benign.tiv_max * 100);

fprintf('\n=== ICC PAPER TARGET VALIDATION ===\n\n');

% ICC target values (from Table I of the paper)
iccTarget_benignAoI = 155;     % ±10% = [139.5, 170.5]
iccTarget_attackAoI = 230;     % ±10% = [207, 253]
iccTarget_attackSLR = 0.8468;  % ±5pp = [0.7968, 0.8968]

fprintf('Target                          ACTUAL          ERROR        STATUS\n');
fprintf('─────────────────────────────────────────────────────────────────────\n');

% Check benign AoI
benignError = abs(benign.avgAoI - iccTarget_benignAoI) / iccTarget_benignAoI * 100;
benignStatus = benignError <= 10 ? '✓ PASS' : '✗ FAIL';
fprintf('Benign Avg AoI (target: 155)     %.2f ms        %.1f%%      %s\n', ...
    benign.avgAoI, benignError, benignStatus);

% Check attack AoI
attackError = abs(attack.avgAoI - iccTarget_attackAoI) / iccTarget_attackAoI * 100;
attackStatus = attackError <= 10 ? '✓ PASS' : '✗ FAIL';
fprintf('Attack Avg AoI (target: 230)     %.2f ms        %.1f%%      %s\n', ...
    attack.avgAoI, attackError, attackStatus);

% Check attack FCW SLR
slrError = abs(attack.slr_FCW - iccTarget_attackSLR) * 100;
slrStatus = slrError <= 5 ? '✓ PASS' : '✗ FAIL';
fprintf('Attack FCW SLR (target: 84.68%%) %.2f%%          %.2fpp     %s\n', ...
    attack.slr_FCW*100, slrError, slrStatus);

fprintf('\n=== NEXT STEPS ===\n\n');
fprintf('1. Review the metrics above to confirm attack impact\n');
fprintf('2. If validation passes, run reproduce_ICC_figures.m to generate\n');
fprintf('   publication-quality figures across multiple attack levels\n');
fprintf('3. For defense evaluation, set attackEnabled=true with a defense\n');
fprintf('   algorithm enabled in the config\n\n');

% Summary
fprintf('=== SUMMARY ===\n');
if benignError <= 10 && attackError <= 10 && slrError <= 5
    fprintf('✓✓✓ All metrics within ICC paper targets! ✓✓✓\n');
else
    fprintf('⚠ Some metrics outside target ranges - may need parameter tuning\n');
end
fprintf('\n');
