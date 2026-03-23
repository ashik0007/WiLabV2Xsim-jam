function solveMDP(phi, psch_prime, Gamma, aoi_thresh, gamma_discount, outputFile)
% solveMDP - Defense D4: Offline MDP Solver
%
% Solves the MDP for optimal scheduling policy via value iteration.
% Run once offline, save policy to file.
%
% State space (2D discretized):
%   aoi_bin: index into 25 equally-spaced bins over [0, 5*Gamma]
%   failures_bin: clamped to [0, 20]
%
% Action space:
%   1 = keep_csr, 2 = release_resched, 3 = escalate_priority
%
% Inputs:
%   phi            - PHY success probability
%   psch_prime     - Effective scheduling probability (after attack)
%   Gamma          - RRI in subframes
%   aoi_thresh     - AoI threshold for reward function
%   gamma_discount - Discount factor (e.g., 0.95)
%   outputFile     - Path to save policy (e.g., 'defenses/mdp_policy.mat')

if nargin < 5
    gamma_discount = 0.95;
end
if nargin < 6
    outputFile = 'defenses/mdp_policy.mat';
end

fprintf('Solving MDP for D4 defense...\n');
fprintf('  phi=%.3f, psch_prime=%.3f, Gamma=%d, aoi_thresh=%d\n', phi, psch_prime, Gamma, aoi_thresh);

%% State space
n_aoi_bins = 25;
n_fail_bins = 21;  % 0 to 20
aoi_max = 5 * Gamma;
aoi_bin_edges = linspace(0, aoi_max, n_aoi_bins + 1);
aoi_bin_centers = (aoi_bin_edges(1:end-1) + aoi_bin_edges(2:end)) / 2;

n_states = n_aoi_bins * n_fail_bins;
n_actions = 3;

%% Value iteration
V = zeros(n_aoi_bins, n_fail_bins);
pi_star = ones(n_aoi_bins, n_fail_bins);  % default: keep_csr
max_iter = 500;
tol = 1e-4;

for iter = 1:max_iter
    V_old = V;

    for ai = 1:n_aoi_bins
        aoi_value = aoi_bin_centers(ai);
        for fi = 1:n_fail_bins
            failures = fi - 1;

            Q = zeros(1, n_actions);

            for a = 1:n_actions
                % Reward
                R = -exp(aoi_value / aoi_thresh) + 1;
                if a == 3  % escalation cost
                    R = R - 0.1;
                end

                % Transition
                if a == 1  % keep_csr
                    % AoI increases by Gamma with prob (1-phi), resets with prob phi
                    % Success: AoI resets to ~Gamma (one RRI)
                    ai_success = min(find(aoi_bin_edges >= Gamma, 1) - 1, n_aoi_bins);
                    if isempty(ai_success) || ai_success < 1
                        ai_success = 1;
                    end
                    % Failure: AoI increases by Gamma
                    new_aoi_fail = aoi_value + Gamma;
                    ai_fail = min(find(aoi_bin_edges >= new_aoi_fail, 1) - 1, n_aoi_bins);
                    if isempty(ai_fail) || ai_fail < 1
                        ai_fail = n_aoi_bins;
                    end

                    fi_success = 1;  % failures reset on success
                    fi_fail = min(fi + 1, n_fail_bins);

                    Q(a) = R + gamma_discount * (phi * V(ai_success, fi_success) + (1 - phi) * V(ai_fail, fi_fail));

                elseif a == 2  % release_resched
                    % AoI increases by geometric delay (mean 1/psch_prime * Gamma)
                    % Then resets
                    mean_delay = Gamma / psch_prime;
                    new_aoi = aoi_value + mean_delay;
                    ai_new = min(find(aoi_bin_edges >= Gamma, 1) - 1, n_aoi_bins);
                    if isempty(ai_new) || ai_new < 1
                        ai_new = 1;
                    end
                    ai_during = min(find(aoi_bin_edges >= new_aoi, 1) - 1, n_aoi_bins);
                    if isempty(ai_during) || ai_during < 1
                        ai_during = n_aoi_bins;
                    end

                    fi_new = 1;
                    % Approximate: phi prob of eventual success after rescheduling
                    Q(a) = R + gamma_discount * (phi * V(ai_new, fi_new) + (1 - phi) * V(ai_during, min(fi + 1, n_fail_bins)));

                elseif a == 3  % escalate_priority
                    % Same as release_resched but with boosted psch
                    psch_boosted = min(psch_prime + 0.2, 1.0);
                    mean_delay = Gamma / psch_boosted;
                    new_aoi = aoi_value + mean_delay;
                    ai_new = min(find(aoi_bin_edges >= Gamma, 1) - 1, n_aoi_bins);
                    if isempty(ai_new) || ai_new < 1
                        ai_new = 1;
                    end
                    ai_during = min(find(aoi_bin_edges >= new_aoi, 1) - 1, n_aoi_bins);
                    if isempty(ai_during) || ai_during < 1
                        ai_during = n_aoi_bins;
                    end

                    fi_new = 1;
                    Q(a) = R + gamma_discount * (phi * V(ai_new, fi_new) + (1 - phi) * V(ai_during, min(fi + 1, n_fail_bins)));
                end
            end

            [V(ai, fi), pi_star(ai, fi)] = max(Q);
        end
    end

    delta = max(abs(V(:) - V_old(:)));
    if delta < tol
        fprintf('  Converged after %d iterations (delta=%.6f)\n', iter, delta);
        break;
    end
    if mod(iter, 50) == 0
        fprintf('  Iteration %d, delta=%.6f\n', iter, delta);
    end
end

%% Save
save(outputFile, 'pi_star', 'V', 'aoi_bin_centers', 'aoi_bin_edges', ...
    'n_aoi_bins', 'n_fail_bins', 'phi', 'psch_prime', 'Gamma', 'aoi_thresh', 'gamma_discount');
fprintf('  Policy saved to: %s\n', outputFile);
fprintf('  Policy matrix size: %d x %d\n', size(pi_star, 1), size(pi_star, 2));

end
