function results = computeAoIMetrics(simParams, simValues, phyParams)
% computeAoIMetrics - Compute all AoI-derived metrics from the stored AoI matrix
%
% Inputs:
%   simParams - simulation parameters (contains attack config)
%   simValues - simulation values (contains aoi_matrix)
%   phyParams - PHY parameters (contains Raw for awareness range)
%
% Output:
%   results - struct with all AoI metrics

results = struct();

if ~isfield(simValues, 'aoi_matrix') || isempty(simValues.aoi_matrix)
    warning('AoI matrix not found. Returning empty results.');
    return;
end

aoi_matrix = simValues.aoi_matrix;
[nVehicles, nSubframes] = size(aoi_matrix);

% Remove initial transient (first 1000 subframes or 10% whichever is smaller)
transient = min(1000, floor(nSubframes * 0.1));
if nSubframes > transient + 100
    aoi_matrix = aoi_matrix(:, transient+1:end);
    nSubframes = size(aoi_matrix, 2);
end

%% Average AoI
results.avgAoI = mean(aoi_matrix(:));
results.avgAoI_perVehicle = mean(aoi_matrix, 2);

%% Percentile AoI (Phase 4 extension)
results.aoi_95pct = prctile(aoi_matrix(:), 95);
results.aoi_99pct = prctile(aoi_matrix(:), 99);

%% Application thresholds (in subframes = ms for 1 ms TTI)
theta_FCW = 100;
theta_EBW = 100;
theta_LCW = 200;

%% AoI Violation Probability
results.pViolation_FCW = mean(aoi_matrix(:) > theta_FCW);
results.pViolation_EBW = mean(aoi_matrix(:) > theta_EBW);
results.pViolation_LCW = mean(aoi_matrix(:) > theta_LCW);

%% Hazard window analysis
W_values = 0:10:3000;  % 0 to 3 seconds, step 10 ms
results.W_values = W_values;
results.hazard_prob_FCW = zeros(size(W_values));
results.hazard_prob_EBW = zeros(size(W_values));
results.hazard_prob_LCW = zeros(size(W_values));

for w_idx = 1:length(W_values)
    W = W_values(w_idx);
    results.hazard_prob_FCW(w_idx) = computeHazardProb(aoi_matrix, theta_FCW, W);
    results.hazard_prob_EBW(w_idx) = computeHazardProb(aoi_matrix, theta_EBW, W);
    results.hazard_prob_LCW(w_idx) = computeHazardProb(aoi_matrix, theta_LCW, W);
end

%% SLR at W = 2 seconds (2000 subframes)
W_target = 2000;
results.slr_FCW = computeSLR(aoi_matrix, theta_FCW, W_target);
results.slr_EBW = computeSLR(aoi_matrix, theta_EBW, W_target);
results.slr_LCW = computeSLR(aoi_matrix, theta_LCW, W_target);

%% Time-in-Violation (TiV) — Phase 4 extension
tiv_all_runs = [];
for v = 1:nVehicles
    violation_flag = aoi_matrix(v, :) > theta_FCW;
    run_lengths = diff([0 violation_flag 0]);
    run_starts = find(run_lengths == 1);
    run_ends = find(run_lengths == -1) - 1;
    if ~isempty(run_starts)
        tiv_runs = run_ends - run_starts + 1;
        tiv_all_runs = [tiv_all_runs, tiv_runs]; %#ok<AGROW>
    end
end

if ~isempty(tiv_all_runs)
    results.tiv_mean = mean(tiv_all_runs);
    results.tiv_max = max(tiv_all_runs);
else
    results.tiv_mean = 0;
    results.tiv_max = 0;
end

%% Resource availability tracking (if available)
if isfield(simValues, 'resource_availability_log')
    results.avg_resource_availability = mean(simValues.resource_availability_log);
else
    results.avg_resource_availability = NaN;
end

end
