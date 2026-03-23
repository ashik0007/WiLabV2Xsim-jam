function deltaBar = computeAnalyticalAoI(x, Psch, phi, Gamma, Rmin, Rmax, Pkeep)
% computeAnalyticalAoI - Implements Eq. (11) from Ashik & Hossain ICC paper
%
% Computes the closed-form average AoI under resource starvation attack.
%
% Inputs:
%   x      - Attack fraction (0 to 1)
%   Psch   - Scheduling probability per subframe for idle vehicles
%   phi    - Per-transmission PHY success probability
%   Gamma  - RRI in subframes (e.g., 100 for 100 ms with 1 ms TTI)
%   Rmin   - Minimum reselection counter (e.g., 5)
%   Rmax   - Maximum reselection counter (e.g., 15)
%   Pkeep  - Probability to keep the same CSR at RC expiry
%
% Output:
%   deltaBar - Average AoI in subframes (ms if TTI = 1 ms)

% Effective scheduling probability under attack
Psch_prime = (1 - x) * Psch;

% Ensure Psch_prime is not zero to avoid division by zero
if Psch_prime < 1e-12
    deltaBar = Inf;
    return;
end

% C0 term: expected time from idle state to first successful transmission
C0 = 1/Psch_prime + (Gamma - 1)/2 + Gamma + 1;

% Average AoI (Eq. 11)
deltaBar = C0 + Gamma * (2/phi - 3/2);

end
