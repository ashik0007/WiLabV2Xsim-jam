function hazardProb = computeHazardProb(aoi_matrix, theta, W)
% computeHazardProb - Compute hazard probability for a given window size
%
% P[at least one AoI violation occurs within a W-length window]
%
% Inputs:
%   aoi_matrix - matrix of AoI values (nVehicles x nSubframes)
%   theta      - AoI threshold (in subframes)
%   W          - Window size (in subframes)
%
% Output:
%   hazardProb - probability that at least one violation occurs in a W-window

if W <= 0
    hazardProb = 0;
    return;
end

[nVehicles, nSubframes] = size(aoi_matrix);

if W > nSubframes
    W = nSubframes;
end

% Binary violation matrix: 1 where AoI exceeds threshold
violation = aoi_matrix > theta;

totalWindows = 0;
violatingWindows = 0;

for v = 1:nVehicles
    viol_v = violation(v, :);
    % Sliding window: check if any violation exists in each window
    % Use cumulative sum for efficiency
    cumViol = cumsum(viol_v);

    nWindows = nSubframes - W + 1;
    if nWindows <= 0
        continue;
    end

    % Number of violations in window [i, i+W-1]
    % = cumViol(i+W-1) - cumViol(i-1) for i > 1
    % = cumViol(i+W-1) for i = 1
    windowViolCount = zeros(1, nWindows);
    windowViolCount(1) = cumViol(W);
    if nWindows > 1
        windowViolCount(2:end) = cumViol(W+1:end) - cumViol(1:nSubframes-W);
    end

    totalWindows = totalWindows + nWindows;
    violatingWindows = violatingWindows + sum(windowViolCount > 0);
end

if totalWindows == 0
    hazardProb = 0;
else
    hazardProb = violatingWindows / totalWindows;
end

end
