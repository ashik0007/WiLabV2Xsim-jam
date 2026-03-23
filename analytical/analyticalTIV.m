function E_tiv = analyticalTIV(theta, phi, Gamma)
% analyticalTIV - E[Time-in-Violation] = E[max(T - theta, 0)]
%
% Computes the expected time-in-violation for sawtooth AoI with
% geometric inter-success time T = Gamma * H, H ~ Geom(phi).
%
% Inputs:
%   theta  - AoI threshold (in subframes)
%   phi    - Per-transmission PHY success probability
%   Gamma  - RRI in subframes (e.g., 100)
%
% Output:
%   E_tiv  - Expected time-in-violation (in subframes)

h_min = ceil(theta / Gamma) + 1;
H_max = h_min + 500;
h = h_min:H_max;
weights = (1 - phi).^(h - 1) .* phi;
E_tiv = Gamma * sum((h - theta/Gamma) .* weights);

end
