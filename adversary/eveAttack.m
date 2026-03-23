function bestBR = eveAttack(bestBR, simParams, timeNow)
% eveAttack - Apply Eve's resource starvation attack
%
% Eve makes a fraction x of CSRs appear occupied to legitimate vehicles
% during their sensing window. This is modeled by removing a fraction x
% of candidates from the eligible CSR list (Option A — abstraction).
%
% Supports extended adversary model (Phase 5):
%   - Burst patterns: periodic, burst, adaptive
%   - Resource targeting: random, targeted, sweeping
%   - Ramp modes: constant, step, gradual
%
% Input:
%   bestBR    - vector of candidate CSR indices (the M best candidates)
%   simParams - simulation parameters struct (must contain attack fields)
%   timeNow   - current simulation time in seconds (optional, for burst/ramp)
%
% Output:
%   bestBR    - reduced candidate CSR list after Eve's attack

if ~isfield(simParams, 'attackEnabled') || ~simParams.attackEnabled
    return;
end

if ~isfield(simParams, 'attackFraction') || simParams.attackFraction <= 0
    return;
end

if nargin < 3
    timeNow = 0;
end

x = simParams.attackFraction;
nOriginal = length(bestBR);

%% Ramp mode: adjust x over time
if isfield(simParams, 'eve_ramp_mode')
    switch simParams.eve_ramp_mode
        case 'step'
            % Step function: x_low before ramp_T, x_high after
            if timeNow * 1000 >= simParams.eve_ramp_T
                x = simParams.eve_x_high;
            else
                x = simParams.eve_x_low;
            end
        case 'gradual'
            % Linear ramp from x_low to x_high over ramp_T ms
            t_ms = timeNow * 1000;
            if t_ms >= simParams.eve_ramp_T
                x = simParams.eve_x_high;
            else
                x = simParams.eve_x_low + (simParams.eve_x_high - simParams.eve_x_low) * (t_ms / simParams.eve_ramp_T);
            end
        % case 'constant' — use x as-is (default)
    end
end

%% Burst pattern: modulate effective x based on time
if isfield(simParams, 'eve_burst_pattern')
    switch simParams.eve_burst_pattern
        case 'burst'
            % Burst mode: for B consecutive ms, remove proportionally more;
            % then for W_idle ms, remove nothing. Net average = x.
            B = simParams.eve_burst_B;
            W_idle = simParams.eve_burst_Widle;
            cycle = B + W_idle;
            t_in_cycle = mod(round(timeNow * 1000), cycle);
            if t_in_cycle < B
                % During burst: scale up so net average over cycle = x
                x_burst = x * cycle / B;
                x = min(x_burst, 0.99);  % cap at 99%
            else
                % During idle: no attack
                x = 0;
            end
        case 'adaptive'
            % Adaptive: if CBR exceeds threshold, reduce attack intensity
            if isfield(simParams, 'currentCBR') && simParams.currentCBR > simParams.eve_cbr_threshold
                x = x * 0.5;  % halve attack during high CBR
            end
        % case 'periodic' — use x as-is (default)
    end
end

%% Compute number of resources to remove
nRemove = round(nOriginal * x);

% Ensure at least 1 resource remains for the vehicle to select
if nRemove >= nOriginal
    nRemove = nOriginal - 1;
end

if nRemove <= 0
    return;
end

%% Resource targeting strategy
if isfield(simParams, 'eve_resource_strategy')
    switch simParams.eve_resource_strategy
        case 'targeted'
            % Remove the top-K% most frequently used resources
            % (approximated here by removing from the beginning of the sorted list,
            %  since bestBR is sorted by ascending sensed power = most used first after sort)
            K_pct = simParams.eve_targeted_K / 100;
            nTargeted = min(round(nOriginal * K_pct), nRemove);
            % Remove the first nTargeted (lowest power = most used in sensing)
            bestBR(1:nTargeted) = [];
            remaining = nRemove - nTargeted;
            if remaining > 0 && length(bestBR) > 1
                removeIdx = randperm(length(bestBR), min(remaining, length(bestBR) - 1));
                bestBR(removeIdx) = [];
            end
            return;

        case 'sweeping'
            % Cycle through resources sequentially based on time
            t_ms = round(timeNow * 1000);
            sweepOffset = mod(t_ms, nOriginal);
            removeIdx = mod(sweepOffset + (0:nRemove-1), nOriginal) + 1;
            removeIdx = unique(min(removeIdx, nOriginal));
            if length(removeIdx) >= nOriginal
                removeIdx = removeIdx(1:nOriginal-1);
            end
            bestBR(removeIdx) = [];
            return;

        % case 'random' — fall through to default random removal
    end
end

%% Default: random removal
removeIdx = randperm(nOriginal, nRemove);
bestBR(removeIdx) = [];

end
