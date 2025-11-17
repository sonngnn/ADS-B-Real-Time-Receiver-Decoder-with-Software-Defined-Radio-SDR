%% Tâche 5 - Comparaison entre delta_f réel et delta_f estimé avec méthode de Fourier (NE MARCHE PAS)
%% clear
clear; % Efface les variables de l'environnement de travail
close all; % Ferme les figures ouvertes
clc; % Efface la console
dbstop if error

% Paramètres

% paramètres PPM 
Ts = 1e-6; % Période d'échantillonnage 
fe = 20e6; % Fréquence d'échantillonnage
Te = 1/fe;
Fse = 20; % Facteur de suréchantillonnage
Tse = Fse * Ts; % Durée d'un symbole en secondes
eb_n0_dB = 1:1:7; % Rapport Eb/N0 en dB
eb_n0 = 10.^(eb_n0_dB/10);
N0 = 10;
Nb = 100; % Nombre de bits

max_delta_t = 100; % Délais temporels maximum en échantillons
max_delta_f = 1000; % Décalage fréquentiel max en Hz

% Paramètres de bruit
sigA2 = 1; % Variance théorique des symboles

p0 = [zeros(1, Fse/2), ones(1, Fse/2)]; % Impulsion pour le bit 0
p1 = [ones(1, Fse/2), zeros(1, Fse/2)]; % Impulsion pour le bit 1
p = 1/2 * (p0 - p1); % Impulsion pour modulation PPM
Eg = sum(abs(p).^2); % Énergie du signal
sigma2 = (sigA2 * Eg) ./ (2 * eb_n0); % Variance du bruit complexe en bande
TEB = zeros(1, length(eb_n0)); % Taux d'erreur binaire (TEB)
Pb = qfunc(sqrt(2 * eb_n0)); % Théorique

for j = 1:length(eb_n0)
   error_cnt = 0; % Initialise le compteur d'erreurs
   bit_cnt = 0; % Initialise le compteur de bits envoyés

   while error_cnt < 100

       delta_t = randi(max_delta_t); % Délais temporels aléatoires
       delta_f = randi(2 * max_delta_f) - max_delta_f; % Décalage fréquentiel aléatoire

       b = randi([0, 1], 1, Nb); % Génération de bits aléatoires

       % Modulation PPM
       % Définition du signal modulé
       sl = zeros(1, length(b) * Fse);
       for i = 1:length(b)
           if b(i) == 0
               Ak = 1;
           else
               Ak = -1;
           end
           sl((i - 1) * Fse + 1:i * Fse) = sl((i - 1) * Fse + 1:i * Fse) + 0.5 + Ak * p;
       end

       % Génération du préambule
       sp = preambule(Fse);
       sl_decal = [zeros(1, delta_t), sp, sl]; % Ajouter le préambule avec décalage temporel

       % Générer le bruit
       nl = sqrt(sigma2(j)/2) * (randn(size(sl_decal)) + 1i * randn(size(sl_decal)));
       
       % Temps d'échantillonnage
       t = (0:Te:(length(sl_decal)-1)*Te);

       % Construire le signal avec préambule, modulation PPM, et bruit
       yl = sl_decal .* exp(-1i * 2 * pi * delta_f * t) + nl;

       % Estimation conjointe de delta_f et delta_t
       delta_f_range = -max_delta_f:max_delta_f; % Plage des valeurs de delta_f à tester
       [delta_t_estime, delta_f_estime, signal_synchronise] = synchronisation_temporelle_freq(yl, Te, sp, delta_f_range);

       % Resynchronisation temporelle et fréquentielle déjà faite par la fonction synchronisation_temporelle_freq

       % Convolution avec l'inverse du filtre
       p_inverse_et_decale = flip(p);
       vl = conv(p_inverse_et_decale, abs(signal_synchronise).^2);

       % Sous-échantillonnage
       vn = vl(Fse:Fse:length(vl));

       % Décision
       b2 = vn < 0; 

       % Adapter la longueur si nécessaire
       len = length(b2) - length(b);
       if len > 0
           b2 = b2(len+1:end);
       elseif len < 0
           b2 = [b2, zeros(1, -len)];
       end

       % Calcul des erreurs
       errors = sum(b ~= b2);
       error_cnt = error_cnt + errors; % Incrémenter le compteur d'erreurs
       bit_cnt = bit_cnt + length(b); % Incrémenter le compteur de bits envoyés

       % Affichage des erreurs pour débogage
       disp(['Eb/N0 = ', num2str(eb_n0_dB(j)), ' dB, Erreurs: ', num2str(error_cnt), ', Bits: ', num2str(bit_cnt)]);
   end
   TEB(j) = error_cnt / bit_cnt; % Calcul du TEB
end



%%
clear all;
close all;
clc;

% Paramètres
Ts = 1e-6; % Période d'échantillonnage
fe = 20e6; % Fréquence d'échantillonnage
Te = 1/fe;
Fse = 20; % Facteur de sur-échantillonnage
Nb = 100; % Nombre de bits par trame
alpha = 1; % Amplitude

% Distorsions
max_delta_t = 100; % Décalage temporel max en Te
max_delta_f = 1000; % Décalage fréquentiel max en Hz
phi0_range = 2 * pi; % Décalage de phase initial phi0

% Générer aléatoirement delta_t, delta_f, et phi0
delta_t = randi(max_delta_t);
delta_f = (rand() * 2 * max_delta_f) - max_delta_f; % Uniforme [-1000 Hz, 1000 Hz]
phi0 = rand() * phi0_range; % Phase initiale aléatoire

% Générer les bits aléatoires
b = randi([0, 1], 1, Nb);

% Modulation PPM
p0 = [zeros(1, Fse/2), ones(1, Fse/2)];
p1 = [ones(1, Fse/2), zeros(1, Fse/2)];
p = 1/2 * (p0 - p1);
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

% Générer le bruit (optionnel)
nl = 0; % Pas de bruit dans ce cas

% Temps d'échantillonnage
t = (0:Te:(length(sl_decal)-1)*Te);

% Ajouter l'effet Doppler
yl = alpha * sl_decal .* exp(-1i * (2 * pi * delta_f * t + phi0)) + nl;

% Méthode de Fourier pour estimer delta_f
N = length(yl); % Nombre de points
fft_yl = fft(yl); % Transformée de Fourier du signal reçu
frequencies = (-N/2:N/2-1)*(fe/N); % Fréquences associées à la FFT

% Trouver la fréquence du pic dans la FFT
[~, idx] = max(abs(fftshift(fft_yl))); 
delta_f_estime = frequencies(idx); % Estimation de delta_f à partir du pic fréquentiel

% Resynchronisation fréquentielle avec delta_f estimé
yl_resync = yl .* exp(1i * 2 * pi * delta_f_estime * t);

% Estimation de delta_t avec l'intercorrélation
rl = abs(yl_resync).^2; % Norme du signal reçu
delta_t_estime = synchro_tmp(rl, sp); % Estimer le décalage temporel

% Afficher les résultats comparatifs
disp(['Delta_f réel : ', num2str(delta_f), ' Hz']);
disp(['Delta_f estimé (Fourier) : ', num2str(delta_f_estime), ' Hz']);
disp(['Erreur absolue sur delta_f : ', num2str(abs(delta_f - delta_f_estime)), ' Hz']);

disp(['Delta_t réel : ', num2str(delta_t)]);
disp(['Delta_t estimé : ', num2str(delta_t_estime)]);



%% Sous-tâche 2
% clear
clear; % Efface les variables de l'environnement de travail
close all; % Ferme les figures ouvertes
clc; % Efface la console
dbstop if error
% Paramètres


% paramètres PPM 
Ts = 1e-6; % Période d'échantillonnage 
fe = 20e6; 
Te = 1/fe;
Fse = 20; 
Tse = Fse * Ts; % Durée d'un symbole en secondes
eb_n0_dB = 1:1:7;
eb_n0 = 10.^(eb_n0_dB/10);
N0=10;
Nb=100;

max_delta_t = 100;
max_delta_f = 1000;
% Paramètres de bruit
sigA2 = 1; % Variance théorique des symboles

p0 = [zeros(1, Fse/2), ones(1, Fse/2)];
p1 = [ones(1, Fse/2), zeros(1, Fse/2)];
p = 1/2 * (p0 - p1);
Eg = sum(abs(p) .^2);
sigma2 = (sigA2 * Eg) ./ (2*eb_n0); % Variance du bruit complexe en bande
TEB = zeros(1,length(eb_n0));
Pb = qfunc(sqrt(2*eb_n0));

for j = 1:length(eb_n0)
   error_cnt = 0; % Initialise error counter
   bit_cnt = 0; % Initialise bit counter


   while error_cnt < 100
       delta_t = randi(max_delta_t);
       delta_f = randi(2 * max_delta_f) - max_delta_f;

       b = randi([0, 1], 1, Nb);

       % Modulation PPM
       %définition du signal
       sl = zeros(1, (length(b) * Fse));
       %définition de sl
       for i = 1:length(b)
           if b(i) == 0
               Ak = 1;
           elseif b(i) == 1
               Ak = -1;
           end
           sl((i - 1) * Fse + 1:i * Fse) = sl((i - 1) * Fse + 1:i * Fse) + 0.5 + Ak * p;
       end
       

       % Fonction de génération de préambule
       sp = preambule(Fse);
       sl_decal = [zeros(1, delta_t) sp sl];
       % Générer le bruit
       nl = sqrt(sigma2(j)/2)*(randn(size(sl_decal)) +1i*randn(size(sl_decal)));
       %nl=0;
       % Temps d'échantillonnage
       t = (0:Te:(length(sl_decal)-1)*Te);

       % Construire le signal en ajoutant le préambule, le signal modulé et le bruit
       yl = sl_decal.*exp(-1i * 2 * pi * delta_f * t) + nl ;

       % Estimation de delta_f
       delta_f_estime = synchro_f(yl);
       
       % Resynchronisation fréquentiel
       yl = yl .* exp(1i * 2 * pi * delta_f_estime * t);

       % Estimation de delta_t
       rl = abs(yl).^2;
       delta_t_estime = synchro_tmp(rl, sp);

       % Resynchronisation temporel
       rl = rl(delta_t_estime + length(sp) + 1:end);

       % Convolution
       p_inverse_et_decale = flip(p);
       vl = conv(p_inverse_et_decale, rl);

       % Sous-échantillonnage
       vn = vl(Fse:Fse:length(vl));

       % Décision
       b2= vn < 0; 

       len = length(b2) - length(b);
       if(len > 0)
           b2 = b2(len+1:end);
       end
       if(len < 0)
           b2 = [b2 zeros(1, -len)];
       end

       errors = sum(b ~= b2);
       error_cnt = error_cnt + errors; % incrémenter le compteur d’erreurs
       bit_cnt = bit_cnt + length(b); % incrémenter le compteur de bits envoyés

       % Debugging output
       disp(['Iteration ', num2str(j), ', error_cnt: ', num2str(error_cnt)]);
   end
   TEB(j) = error_cnt / bit_cnt;
end


% Tracer le TEB
figure;
semilogy(eb_n0_dB, TEB, 'o-');
hold on;
semilogy(eb_n0_dB, Pb, 'r-');
title('Evolution du TEB en fonction du rapport Eb/N0');
xlabel('Rapport Eb/N0 (dB)');
ylabel('TEB');
legend('TEB simulé', 'TEB théorique');
grid on;