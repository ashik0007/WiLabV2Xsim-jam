function [priority_new, psch_boost] = defensePriorityEscalation(failures, K_thresh, priority_base, priority_max)
% defensePriorityEscalation - Defense D2: Priority Escalation
%
% After K consecutive failures to secure a CSR, escalate priority to improve P_sch.
%
% Inputs:
%   failures      - Number of consecutive subframes in Idle without securing a CSR
%   K_thresh      - Failure threshold to trigger escalation (e.g., 5)
%   priority_base - Base priority level (e.g., 1)
%   priority_max  - Maximum priority level (e.g., 3)
%
% Outputs:
%   priority_new  - Updated priority level
%   psch_boost    - Additional scheduling probability boost

if failures >= K_thresh
    priority_new = min(priority_base + 1, priority_max);
    psch_boost = min(0.1 * (failures - K_thresh + 1), 0.3);
else
    priority_new = priority_base;
    psch_boost = 0;
end

end
