function pViol = analyticalTailAoI(theta, phi, psch_prime, Gamma)
% analyticalTailAoI - P[AoI > theta] for sawtooth AoI with geometric inter-success time
%
% The inter-success time T = Gamma * H where H ~ Geom(phi).
% Using renewal theory for sawtooth AoI:
%   P[AoI > theta] ~ (1/E[T]) * E[max(T - theta, 0)]
%
% Inputs:
%   theta      - AoI threshold (in subframes)
%   phi        - Per-transmission PHY success probability
%   psch_prime - Effective scheduling probability (after attack)
%   Gamma      - RRI in subframes (e.g., 100)
%
% Output:
%   pViol - P[AoI > theta]

% Expected inter-success time
ET = Gamma / phi;

% Compute E[max(T - theta, 0)] via truncated sum over geometric RV h
h_min = ceil(theta / Gamma) + 1;
H_max = h_min + 500;  % truncation; verify convergence

h = h_min:H_max;
weights = (1 - phi).^(h - 1) .* phi;
E_excess = Gamma * sum((h - theta/Gamma) .* weights);

pViol = E_excess / ET;
pViol = min(max(pViol, 0), 1);  % clamp to [0,1]

% Convergence check
if H_max > h_min && abs(weights(end)) > 1e-10
    warning('analyticalTailAoI: truncation may be insufficient. Last weight = %.2e', weights(end));
end

end
