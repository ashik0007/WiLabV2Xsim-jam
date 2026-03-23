function slr = computeSLR(aoi_matrix, theta, W)
% computeSLR - Compute Safety Level Reliability for a given application
%
% SLR = 1 - P[at least one AoI violation in a hazard window of size W]
%
% Inputs:
%   aoi_matrix - matrix of AoI values (nVehicles x nSubframes)
%   theta      - AoI threshold for the application (in subframes/ms)
%   W          - Hazard window size (in subframes/ms)
%
% Output:
%   slr - Safety Level Reliability (0 to 1)

hazardProb = computeHazardProb(aoi_matrix, theta, W);
slr = 1 - hazardProb;

end
