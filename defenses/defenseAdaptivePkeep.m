function pkeep_new = defenseAdaptivePkeep(aoi_current, aoi_thresh, pkeep_base, pkeep_max)
% defenseAdaptivePkeep - Defense D1: Adaptive P_keep
%
% Increases P_keep as AoI approaches the threshold.
% Rationale: holding the CSR longer reduces idle-state risk under resource scarcity.
%
% Inputs:
%   aoi_current  - Current AoI for this vehicle (subframes)
%   aoi_thresh   - AoI threshold for the application (subframes)
%   pkeep_base   - Base P_keep value (e.g., 0.4)
%   pkeep_max    - Maximum P_keep value (e.g., 0.8)
%
% Output:
%   pkeep_new    - Adjusted P_keep value

margin = aoi_thresh - aoi_current;
if margin < 0.5 * aoi_thresh
    scale = 1 - margin / (0.5 * aoi_thresh);
    pkeep_new = pkeep_base + (pkeep_max - pkeep_base) * scale;
    pkeep_new = min(pkeep_new, pkeep_max);
else
    pkeep_new = pkeep_base;
end

end
