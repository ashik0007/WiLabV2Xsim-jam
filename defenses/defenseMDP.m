function action = defenseMDP(aoi_current, failures, policyData)
% defenseMDP - Defense D4: Runtime MDP Policy Lookup
%
% Loads pre-computed policy and looks up the optimal action for the current state.
%
% Inputs:
%   aoi_current - Current AoI for this vehicle (subframes)
%   failures    - Number of consecutive scheduling failures
%   policyData  - Struct loaded from mdp_policy.mat (pi_star, aoi_bin_edges, etc.)
%
% Output:
%   action - Optimal action: 1=keep_csr, 2=release_resched, 3=escalate_priority

% Discretize AoI into bin
ai = find(policyData.aoi_bin_edges >= aoi_current, 1) - 1;
if isempty(ai) || ai < 1
    ai = 1;
end
if ai > policyData.n_aoi_bins
    ai = policyData.n_aoi_bins;
end

% Discretize failures
fi = min(failures + 1, policyData.n_fail_bins);  % +1 because index starts at 1
fi = max(fi, 1);

% Look up policy
action = policyData.pi_star(ai, fi);

end
