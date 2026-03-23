function [detected, vrate] = defenseAttackDetector(aoi_history, aoi_thresh, K_window, V_thresh)
% defenseAttackDetector - Defense D3: AoI-Based Attack Detector
%
% Rolling window attack detector.
% Declares attack if recent AoI violation rate exceeds V_thresh.
%
% Inputs:
%   aoi_history - Vector of recent AoI values for one vehicle
%   aoi_thresh  - AoI threshold for declaring a violation
%   K_window    - Window size (in subframes) for violation rate computation
%   V_thresh    - Violation rate threshold to declare attack
%
% Outputs:
%   detected - true if attack is detected
%   vrate    - Current violation rate in the window

if length(aoi_history) < K_window
    detected = false;
    vrate = NaN;
    return;
end

window = aoi_history(end - K_window + 1 : end);
vrate = sum(window > aoi_thresh) / K_window;
detected = (vrate >= V_thresh);

end
