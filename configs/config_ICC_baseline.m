function params = config_ICC_baseline()
% config_ICC_baseline - Returns the exact Table I parameters from the ICC paper
%
% "Analyzing the Impact of Adversarial Attacks on C-V2X–Enabled Road Safety:
%  An Age of Information Perspective" — Ashik & Hossain, IEEE ICC
%
% Usage:
%   params = config_ICC_baseline();
%   WiLabV2Xsim('Highway3GPP.cfg', params{:});

params = { ...
    'simulationTime', 30, ...       % seconds (use longer for stable results)
    'rho', 100, ...                  % 100 vehicles/km
    'beaconSizeBytes', 150, ...      % 150 B BSM
    'MCS_NR', 4, ...                 % MCS index 4
    'SCS_NR', 15, ...                % 15 kHz subcarrier spacing
    'sizeSubchannel', 10, ...        % 10 RBs per subchannel
    'probResKeep', 0.4, ...          % P_keep = 0.4
    'powerThresholdAutonomous', -126, ... % Sensing threshold -126 dBm
    'raw', 300, ...                  % Awareness range 300 m
    'mode5G', 1, ...                 % 5G NR-V2X
    'BRAlgorithm', 18, ...           % 3GPP Mode 2 (autonomous/SPS)
    'attackEnabled', false, ...      % No attack (benign baseline)
    'attackFraction', 0 ...          % x = 0
};

end
