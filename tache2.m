clear; 
close all; 
clc;

%% Sous-tâche 1, 2, 3

% Ces sous-tâches théoriques ont été réalisées sur papier

%% Sous-tâche 4

% Paramètres
Ts = 1;  % Largeur de la porte
Te = 1e-3;  % Intervalle de temps (précision temporelle)
t = -2*Ts:Te:2*Ts;  % Plage temporelle

% Fonction porte de largeur Ts/2 centrée en t0
porte = @(t, t0, width) double(abs(t - t0) <= width/2);

% Définition de p(t)
p_t = 1/2 * porte(t, 3*Ts/4, Ts/2) - 1/2 * porte(t, Ts/4, Ts/2);

% Calcul de l'autocorrélation
[autocorr_p, lags] = xcorr(p_t, 'normalized');  % Autocorrélation normalisée
lags = lags * Te;  % Conversion des décalages en temps

% Calcul de Rsl_tilde
Rsl_tilde = 0.5 + (1/Ts) * autocorr_p;

% Affichage de p(t) et de l'autocorrélation
figure;
subplot(3, 1, 1);
plot(t, p_t, 'LineWidth', 1.5);
title('Fonction p(t)');
xlabel('Temps (s)');
ylabel('Amplitude');
grid on;

subplot(3, 1, 2);
plot(lags, autocorr_p, 'LineWidth', 1.5);
title('Autocorrélation de p(t)');
xlabel('Décalage temporel (s)');
ylabel('Amplitude');
grid on;

% Affichage de Rsl_tilde
subplot(3, 1, 3);
plot(lags, Rsl_tilde, 'LineWidth', 1.5);
title('Rsl\_tilde = 0.5 + 1/Ts * Autocorrélation');
xlabel('Décalage temporel (s)');
ylabel('Amplitude');
grid on;


%% Sous-tâche 5

% Cette sous-tâche théorique a été réalisée sur papier.


%% Sous-tâche 6

clear all
close all
clc

Nb = 1000;  
Ts = 10^-6;
fe = 20*10^6;
Te = 1/fe;
Fse = Ts/Te;

% Génération d'une séquence binaire aléatoire
b = randi([0, 1], 1, Nb);

N = length(b)*Fse;
sl = zeros(1, N);

p0 = [zeros(1, Fse/2), ones(1, Fse/2)];  
p1 = [ones(1, Fse/2), zeros(1, Fse/2)]; 

for k = 1:length(b)
    if b(k) == 0
        sl((k-1)*Fse+1:k*Fse) = p0;
    else
        sl((k-1)*Fse+1:k*Fse) = p1;
    end
end

mu = 0;
sigma = 0.5;
bbgc = 0;

sl_bruite = sl;

filtre_adapte = fliplr(p1);
rl = conv(sl_bruite, filtre_adapte);

% Échantillonnage à Ts/2
rl_echantillonne = rl(Fse:Fse/2:end-1);

% Calcul de la DSP du signal sl
NFFT = 256;  % Nombre de points FFT
y_dsp = Mon_Welch(sl, NFFT, fe);

% Fréquences correspondantes
frequencies = (-NFFT/2:NFFT/2-1) * (fe/NFFT);

% Calcul de la DSP théorique
S_theorique = zeros(1, NFFT);
for i = 1:NFFT
    f = frequencies(i);
    sinc_part = sinc(f * Ts / 2);
    S_theorique(i) = (pi^2 / 16) * (f^2) * (Ts^3) * sinc_part^4;
end
% Ajouter le pic de Dirac à la fréquence 0
S_theorique(1) = S_theorique(1) + 1/4;  % Ajouter 1/4 à la position correspondante

% Tracer la DSP théorique et simulée
figure;
hold on;
plot(frequencies, 10*log10(y_dsp), 'DisplayName', 'DSP Simulée');  % DSP simulée
plot(frequencies, 10*log10(S_theorique), 'DisplayName', 'DSP Théorique');  % DSP théorique
title('Comparaison entre DSP Simulée et DSP Théorique');
xlabel('Fréquence (Hz)');
ylabel('DSP (dB)');
grid on;
legend show;
hold off;
