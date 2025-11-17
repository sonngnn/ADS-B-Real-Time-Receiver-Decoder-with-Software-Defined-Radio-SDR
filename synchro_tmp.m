function delta_t_estime = synchro_tmp(rl, sp)
    Tp = length(sp); % Durée du préambule
    delta_max = 0;
    rho_max = 0;
    
    % Calcul de la corrélation croisée
    for dt = 1:(length(rl) - Tp + 1)
        num = sum(rl(dt:(dt + Tp - 1)) .* sp);
        den = sqrt(sum(abs(rl(dt:(dt + Tp - 1))).^2) * sum(abs(sp).^2));
        rho = abs(num / den);
        if rho > rho_max
            rho_max = rho;
            delta_max = dt;
        end
    end
    delta_t_estime = delta_max - 1; % Retourne l'estimation de delta_t
end
