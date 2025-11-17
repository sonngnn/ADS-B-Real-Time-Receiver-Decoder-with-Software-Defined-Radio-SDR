%% Sous-tâche 6 : Vérification de l'estimation de delta_t sans bruit

clear;
close all;
clc;

% Paramètres
Ts = 1e-6; % Période d'échantillonnage
fe = 20e6; % Fréquence d'échantillonnage
Te = 1/fe;
Fse = 20;
Tse = Fse * Ts; % Durée d'un symbole
Nb = 100; % Nombre de bits par trame
alpha = 1;

% Distorsions
max_delta_t = 100; % en Te
max_delta_f = 1000; % en Hz
phi0_range = 2 * pi; % phi0 entre 0 et 2π

% Paramètres de bruit (sans bruit ici)
sigA2 = 1; % Variance théorique des symboles
p0 = [zeros(1, Fse/2), ones(1, Fse/2)];
p1 = [ones(1, Fse/2), zeros(1, Fse/2)];
p = 1/2 * (p0 - p1); % Impulsion

% Générer aléatoirement delta_t, delta_f, et phi0
delta_t = randi(max_delta_t);
delta_f = (rand() * 2 * max_delta_f) - max_delta_f; % Uniforme [-1kHz, 1kHz]
phi0 = rand() * phi0_range;

% Générer les bits aléatoires
b = randi([0, 1], 1, Nb);

% Modulation PPM
sl = zeros(1, length(b) * Fse);
for i = 1:length(b)
    if b(i) == 0
        Ak = 1;
    else
        Ak = -1;
    end
    sl((i - 1) * Fse + 1:i * Fse) = sl((i - 1) * Fse + 1:i * Fse) + 0.5 + Ak * p;
end

% Générer le préambule
sp = preambule(Fse);
sl_decal = [zeros(1, delta_t), sp, sl]; % Ajouter le préambule et le décalage temporel

% Générer le bruit (sans bruit ici)
nl = 0; % Pas de bruit pour la sous-tâche 6

% Temps d'échantillonnage
t = (0:Te:(length(sl_decal)-1)*Te);

% Ajouter l'effet Doppler (même si ce n'est pas pertinent sans bruit)
yl = alpha * sl_decal .* exp(-1i * (2 * pi * delta_f * t + phi0)) + nl;

% Estimation de delta_t avec l'intercorrélation
rl = abs(yl).^2; % Norme du signal reçu
delta_t_estime = synchro_tmp(rl, sp); % Estimer le décalage temporel

% Afficher les résultats
disp(['Delta_t réel : ', num2str(delta_t)]);
disp(['Delta_t estimé : ', num2str(delta_t_estime)]);


%% Sous-tâche 7

% clear
clear;
close all;
clc;
dbstop if error

% Paramètres
Ts = 1e-6; % Periode d'echantillonnage
fe = 20e6; % Fréquence d'echantillonnage
Te = 1/fe;
Fse = 20;
Tse = Fse * Ts; % Durée d'un symbole
eb_n0_dB = 0:1:10; % Eb/N0 en dB
eb_n0 = 10.^(eb_n0_dB/10);
Nb = 100; % Nombre de bits par trame
alpha = 1;

% Distorsions
max_delta_t = 100; % en Te
max_delta_f = 1000; % en Hz
phi0_range = 2 * pi; % ϕ0 entre 0 et 2π

% Paramètres de bruit
sigA2 = 1; % Variance théorique des symboles
p0 = [zeros(1, Fse/2), ones(1, Fse/2)];
p1 = [ones(1, Fse/2), zeros(1, Fse/2)];
p = 1/2 * (p0 - p1); % Impulsion
Eg = sum(abs(p) .^2); % Énergie du signal
sigma2 = (sigA2 * Eg) ./ (2*eb_n0); % Variance du bruit complexe en bande
TEB = zeros(1, length(eb_n0));
Pb = qfunc(sqrt(2*eb_n0)); % Théorique

for j = 1:length(eb_n0)
    error_cnt = 0; % Initialise error counter
    bit_cnt = 0; % Initialise bit counter
    
    while error_cnt < 100 % Nombre d'erreurs de bit à atteindre pour précision
        % Générer aléatoirement delta_t, delta_f, et ϕ0
        delta_t = randi(max_delta_t);
        delta_f = (rand() * 2 * max_delta_f) - max_delta_f; % Uniforme [-1kHz, 1kHz]
        phi0 = rand() * phi0_range;

        % Générer les bits aléatoires
        b = randi([0, 1], 1, Nb);
        
        % Modulation PPM
        sl = zeros(1, length(b) * Fse);
        for i = 1:length(b)
            if b(i) == 0
                Ak = 1;
            else
                Ak = -1;
            end
            sl((i - 1) * Fse + 1:i * Fse) = sl((i - 1) * Fse + 1:i * Fse) + 0.5 + Ak * p;
        end
        
        % Générer le préambule
        sp = preambule(Fse);
        sl_decal = [zeros(1, delta_t), sp, sl]; % Ajouter le préambule et le décalage temporel

        % Générer le bruit
        % nl = 0;  %%Pas de bruit pour la sous-tâche 6
        nl = sqrt(sigma2(j)/2) * (randn(size(sl_decal)) + 1i * randn(size(sl_decal)));
        
        % Temps d'échantillonnage
        t = (0:Te:(length(sl_decal)-1)*Te);
        
        % Ajouter l'effet Doppler et le bruit
        yl = alpha*sl_decal .* exp(-1i * (2 * pi * delta_f * t + phi0)) + nl;
        
        % Estimation de delta_t avec l'intercorrélation
        rl = abs(yl).^2; % Norme du signal reçu
        delta_t_estime = synchro_tmp(rl, sp); % Estimer le décalage temporel

        % Resynchronisation et convolution
        rl_sync = rl(delta_t_estime + length(sp) + 1:end); % Décaler le signal de delta_t
        vl = conv(flip(p), rl_sync); % Convolution avec l'inverse du filtre
        vn = vl(Fse:Fse:end); % Sous-échantillonnage

        % Décision
        b2 = vn < 0; % Décision sur le symbole

        % Adapter la longueur si nécessaire
        len_diff = length(b2) - length(b);
        if len_diff > 0
            b2 = b2(len_diff+1:end);
        elseif len_diff < 0
            b2 = [b2, zeros(1, -len_diff)];
        end
        
        % Calculer les erreurs
        errors = sum(b ~= b2);
        error_cnt = error_cnt + errors;
        bit_cnt = bit_cnt + length(b);
        
        disp(['Eb/N0 = ', num2str(eb_n0_dB(j)), ' dB, Erreurs: ', num2str(error_cnt), ', Bits: ', num2str(bit_cnt)]);
    end
    TEB(j) = error_cnt / bit_cnt; % Calculer le TEB
end

% Tracer le TEB
figure;
semilogy(eb_n0_dB, TEB, 'o-');
hold on;
semilogy(eb_n0_dB, Pb, 'r-');
title('TEB en fonction de Eb/N0');
xlabel('Eb/N0 (dB)');
ylabel('TEB');
legend('TEB simulé', 'TEB théorique');
grid on;

%%