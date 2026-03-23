function configs = config_attack_sweep()
% config_attack_sweep - Returns configs for attack fraction sweep
%
% Returns a struct array with configs for x in {0, 0.5, 0.8, 0.9}
% Each config overrides the baseline with the appropriate attack settings.

baseParams = config_ICC_baseline();

attackFractions = [0, 0.5, 0.8, 0.9];
configs = cell(length(attackFractions), 1);

for i = 1:length(attackFractions)
    x = attackFractions(i);
    if x == 0
        attackParams = {'attackEnabled', false, 'attackFraction', 0};
    else
        attackParams = {'attackEnabled', true, 'attackFraction', x};
    end
    % Merge base params with attack params (attack params override)
    configs{i} = [baseParams, attackParams];
end

end
