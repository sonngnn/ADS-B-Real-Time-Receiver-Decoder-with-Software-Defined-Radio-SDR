function [delta_f_estime] = synchro_f(yl)
    max_delta_f = 1000;
    t = (0:1:length(yl)-1);
    angles = zeros(1, 2*max_delta_f + 1);
    for i = 1:(2*max_delta_f + 1)
        delta_f = i - max_delta_f - 1; % Calculez delta_f en fonction de i
        al = yl .* exp(1j*2*pi*delta_f*t);
        angles(i) = sum(abs(angle(al))); % Calcul de l'angle cumulé pour delta_f
    end
    [~, i] = min(angles);
    delta_f_estime = i - max_delta_f - 1;
end