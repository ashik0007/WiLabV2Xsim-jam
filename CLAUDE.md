# CLAUDE.md — Project State

## Last Updated
2026-03-23 — Phases 0-7 implementation complete (pending MATLAB validation)

## What Has Been Done

### Phase 0: Codebase Mapping (Complete)
- Full directory survey of 174 .m files
- Key entry points identified: `WiLabV2Xsim.m` → `mainV2X.m` → CV2X event handlers
- Variable mapping from paper notation to code (see table below)
- Three hook locations for attack/AoI injection documented

### Phase 1: Resource Starvation Attack (Complete)
- **`adversary/eveAttack.m`** — Core attack logic using Option A (candidate CSR removal); supports Phase 5 extensions (burst, targeted, sweeping, ramp modes)
- **`adversary/eveAttackConfig.m`** — Default attack parameter initialization
- **`adversary/initiateAttackParameters.m`** — Config file + command-line parameter parsing via `addNewParam` (integrated into simulator's parameter framework)
- **Modified `MatFilesInit/initiateParameters.m`** (line 57-58) — Added call to `initiateAttackParameters`
- **Modified `MatFilesResourceAllocationCV2X/BRreassignment3GPPautonomous.m`** (line 284-287) — Added `eveAttack()` call after candidate CSR list is built, before random selection

### Phase 2: AoI Measurement (Complete)
- **Modified `MainFiles/mainInit.m`** (line 544+) — Added AoI tracking structures: `aoi_lastGenTime`, `aoi_current`, `aoi_matrix`, `aoi_subframeCount`
- **Modified `MainFiles/mainV2X.m`** (line 202+) — Added per-TTI AoI increment for all active C-V2X vehicles, with matrix storage and running-stats fallback for long simulations
- **Modified `MainFilesCV2X/updateKPICV2X.m`** (line 12+) — Added AoI reset on successful packet reception using `correctRxList` from `elaborateFateRxCV2X`. Resets AoI to (current_subframe - packet_generation_subframe)
- **Modified `WiLabV2Xsim.m`** (line 382+) — Added post-simulation AoI metrics computation, console printing, and `.mat` file saving
- **`metrics/computeAoIMetrics.m`** — Computes: avgAoI, 95th/99th percentile, violation probability (FCW/EBW/LCW), hazard window analysis, SLR, Time-in-Violation
- **`metrics/computeHazardProb.m`** — Sliding window hazard probability computation
- **`metrics/computeSLR.m`** — Safety Level Reliability = 1 - hazard_prob
- **`analytical/computeAnalyticalAoI.m`** — Implements Eq. (11) from ICC paper: closed-form average AoI

### Phase 3: ICC Figure Reproduction (Script Complete)
- **`reproduce_ICC_figures.m`** — Runs full simulation sweep across x ∈ {0, 0.5, 0.8, 0.9} with 5 seeds, generates Figures R1-R6, prints pass/fail report

### Phase 4: Tail AoI Metrics (Complete)
- **`analytical/analyticalTailAoI.m`** — P[AoI > θ] via renewal theory with geometric inter-success time
- **`analytical/analyticalTIV.m`** — E[Time-in-Violation] = E[max(T - θ, 0)]
- TiV computation integrated into `computeAoIMetrics.m`

### Phase 5: Extended Adversary Model (Complete)
- **`adversary/eveAttack.m`** — Extended with burst patterns (periodic/burst/adaptive), resource targeting (random/targeted/sweeping), ramp modes (constant/step/gradual)
- **`adversary/eveAttackConfig.m`** — All extended parameters with defaults
- **`configs/config_extended_adversary.m`** — Parameter sweeps for extended adversary experiments

### Phase 6: Defense Framework (Complete)
- **`defenses/defenseAdaptivePkeep.m`** — D1: Adaptive P_keep (increases as AoI approaches threshold)
- **`defenses/defensePriorityEscalation.m`** — D2: Priority escalation after K consecutive failures
- **`defenses/defenseAttackDetector.m`** — D3: Rolling window AoI-based attack detector
- **`defenses/solveMDP.m`** — D4: Offline MDP value iteration solver (25 AoI bins × 21 failure bins × 3 actions)
- **`defenses/defenseMDP.m`** — D4: Runtime policy lookup from pre-computed `mdp_policy.mat`
- **`configs/config_defense_eval.m`** — D1-D4 comparison configs (6 configurations)
- Note: D1-D4 functions are standalone; integration into the simulator's main loop requires enabling per-vehicle defense hooks (not yet wired into `BRreassignment3GPPautonomous.m`)

### Phase 7: Output & Figures (Complete)
- **`plotting/plotResults_journal.m`** — IEEE TVT publication figure generator (9 figures, B&W safe, Times New Roman 8pt, 3.5" single column)
- **`plotting/reproduce_ICC_plots.m`** — ICC-specific figure generator from result files
- **`runAllExperiments.m`** — Master experiment script (3 experiments: AoI vs attack, AoI vs density, AoI vs P_keep)
- AoI results saved as `aoi_results_[simID].mat` with full `aoiResults` struct

## Current Status
All code for Phases 0-7 is implemented. The simulator can run with attack parameters and will track/output AoI metrics. **MATLAB license is not available on this machine**, so runtime validation is pending. The code needs to be tested on a licensed MATLAB installation.

## What Still Needs To Be Done
1. **Runtime validation**: Run `reproduce_ICC_figures.m` on a licensed MATLAB and verify pass/fail criteria
2. **Defense integration**: Wire D1-D4 defense functions into the main simulation loop (currently standalone functions; hooks into `BRreassignment3GPPautonomous.m` needed for P_keep adjustment and priority escalation at runtime)
3. **MDP policy generation**: Run `solveMDP(0.85, 0.1, 100, 100, 0.95)` to generate `defenses/mdp_policy.mat`
4. **Tune analytical parameters**: Adjust P_sch and φ to match simulation results (currently P_sch=1.0, φ=0.85 — these are approximations)
5. **Extended adversary validation**: Verify burst/targeted/sweeping attack modes produce distinct AoI distributions

## Key Variable Name Map

| Paper Notation | Variable Name in Code | File Where Defined |
|---|---|---|
| P_keep | `simParams.probResKeep` | `MatFilesInit/initiateBRAssignmentAlgorithm.m:126` |
| RC (reselection counter) | `stationManagement.resReselectionCounterCV2X` | `BRreassignment3GPPautonomous.m:92,143` |
| R_min | `simParams.minRandValueMode4` → 5 | `findRCintervalAutonomous.m:5` |
| R_max | `simParams.maxRandValueMode4` → 15 | `findRCintervalAutonomous.m:6` |
| Γ (RRI in subframes) | `appParams.NbeaconsT` = 100 | `calculateNB.m:147` / `calculateNB_5G.m:18` |
| T_RRI (RRI in seconds) | `appParams.allocationPeriod` = 0.1 | `initiateApplicationParameters.m:14` |
| P_sch | Not explicit (see note below) | — |
| φ (PHY success prob) | Per-packet SINR check | `elaborateFateRxCV2X.m:50` |
| Sensing threshold | `simParams.powerThresholdAutonomous` | `initiateBRAssignmentAlgorithm.m:185` |
| x (attack fraction) | `simParams.attackFraction` | `adversary/initiateAttackParameters.m` |
| AoI_i(t) | `simValues.aoi_current(i)` | `MainFiles/mainInit.m` (init), `mainV2X.m` (increment), `updateKPICV2X.m` (reset) |

**Note on P_sch**: The simulator uses event-driven sensing-based selection (not a per-subframe Bernoulli trial). P_sch in the analytical model abstracts the probability that an idle vehicle successfully schedules a resource in a given subframe. In Option A attack model, the effective pool reduction directly models P'_sch = (1-x) · P_sch.

## Hook Locations for Attack and AoI Injection

### Hook 1: CSR Selection (Attack)
**File**: `MatFilesResourceAllocationCV2X/BRreassignment3GPPautonomous.m:284-287`
After `bestBR = bestBR(1:MBest)`, calls `eveAttack(bestBR, simParams, timeManagement.timeNow)` to remove fraction x of candidates.

### Hook 2: Packet Reception (AoI Reset)
**File**: `MainFilesCV2X/updateKPICV2X.m:12-30`
After `elaborateFateRxCV2X` returns `fateRxListRawMax`, resets `simValues.aoi_current(txID)` for TX vehicles with successful receptions within R_AW.

### Hook 3: TTI Boundary (AoI Increment)
**File**: `MainFiles/mainV2X.m:202-217`
After `mainCV2XttiEnds` and before `mainCV2XttiStarts`, increments `aoi_current` by 1 for all active CV2X vehicles and stores in `aoi_matrix`.

## Known Issues / Caveats
- **MATLAB license**: Not available on development machine; all code is untested at runtime
- **Option A abstraction**: Attack is modeled by CSR pool reduction, not explicit Eve transmissions. Noted in code.
- **P_sch approximation**: Set to 1.0 in analytical model (assumes immediate scheduling after sensing). May need tuning.
- **φ approximation**: Set to 0.85 in analytical model. Should be calibrated from benign simulation PRR.
- **Default sensing threshold**: Code default is -110 dBm; paper uses -126 dBm. Must override via config.
- **Default MCS**: Code default is 7; paper uses 4. Must override via config.
- **Defense integration**: D1-D4 functions are standalone. Wiring them into the main loop requires additional hooks in `BRreassignment3GPPautonomous.m` for runtime P_keep adjustment and priority escalation.
- **Memory**: AoI matrix is capped at 50,000 subframes (50 seconds). For longer simulations, running statistics are accumulated.

## How To Run

```matlab
% Add all paths
addpath(genpath('.'));

% Quick validation (benign baseline, 10 seconds):
WiLabV2Xsim('Highway3GPP.cfg', 'rho', 100, 'beaconSizeBytes', 150, ...
    'MCS_NR', 4, 'SCS_NR', 15, 'sizeSubchannel', 10, ...
    'probResKeep', 0.4, 'powerThresholdAutonomous', -126, ...
    'simulationTime', 10, 'raw', 300, 'seed', 1, ...
    'attackEnabled', false, 'attackFraction', 0)

% Run with attack (x=0.9):
WiLabV2Xsim('Highway3GPP.cfg', 'rho', 100, 'beaconSizeBytes', 150, ...
    'MCS_NR', 4, 'SCS_NR', 15, 'sizeSubchannel', 10, ...
    'probResKeep', 0.4, 'powerThresholdAutonomous', -126, ...
    'simulationTime', 30, 'raw', 300, 'seed', 1, ...
    'attackEnabled', true, 'attackFraction', 0.9)

% Full ICC reproduction (all attack levels, 5 seeds each):
reproduce_ICC_figures

% Full journal experiment suite:
runAllExperiments

% Generate demo publication figures:
plotResults_journal('demo')

% Solve MDP for D4 defense (run once):
solveMDP(0.85, 0.1, 100, 100, 0.95, 'defenses/mdp_policy.mat')
```

## File Organization

```
WiLabV2Xsim-jam/
├── CLAUDE.md                          ← this file (always up to date)
├── reproduce_ICC_figures.m            ← Phase 3 reproduction script
├── runAllExperiments.m                ← master journal experiment script
├── adversary/
│   ├── eveAttack.m                    ← Phase 1+5: core attack + extended adversary
│   ├── eveAttackConfig.m              ← all Eve parameters with defaults
│   └── initiateAttackParameters.m     ← config/CLI parameter parsing
├── metrics/
│   ├── computeAoIMetrics.m            ← Phase 2+4: all AoI-derived metrics
│   ├── computeHazardProb.m            ← Phase 2: sliding window hazard calc
│   └── computeSLR.m                   ← Phase 2: SLR per application
├── analytical/
│   ├── computeAnalyticalAoI.m         ← Phase 2: Eq.(11) from ICC paper
│   ├── analyticalTailAoI.m            ← Phase 4: P[AoI > theta]
│   └── analyticalTIV.m               ← Phase 4: E[TiV]
├── defenses/
│   ├── defenseAdaptivePkeep.m         ← Phase 6: D1
│   ├── defensePriorityEscalation.m    ← Phase 6: D2
│   ├── defenseAttackDetector.m        ← Phase 6: D3
│   ├── solveMDP.m                     ← Phase 6: D4 offline solver
│   └── defenseMDP.m                   ← Phase 6: D4 runtime lookup
├── configs/
│   ├── config_ICC_baseline.m          ← exact Table I parameters
│   ├── config_attack_sweep.m          ← x ∈ {0, 0.5, 0.8, 0.9}
│   ├── config_extended_adversary.m    ← burst/targeted/ramp sweeps
│   └── config_defense_eval.m          ← D1–D4 comparison
├── plotting/
│   ├── reproduce_ICC_plots.m          ← Phase 3 figures from result files
│   └── plotResults_journal.m          ← Phase 7 all journal figures
│
├── [Modified existing files:]
│   ├── MatFilesInit/initiateParameters.m          ← +2 lines (attack param init)
│   ├── MatFilesResourceAllocationCV2X/
│   │   └── BRreassignment3GPPautonomous.m         ← +3 lines (eveAttack hook)
│   ├── MainFiles/mainInit.m                       ← +14 lines (AoI struct init)
│   ├── MainFiles/mainV2X.m                        ← +13 lines (AoI increment)
│   ├── MainFilesCV2X/updateKPICV2X.m              ← +16 lines (AoI reset)
│   └── WiLabV2Xsim.m                             ← +30 lines (AoI output)
```
