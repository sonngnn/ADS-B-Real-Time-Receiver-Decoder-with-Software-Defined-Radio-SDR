%% Sous-tâche 1

clear all;
close all;
clc;

Ts = 10^-6;                    
fe = 20*10^6;                  
Te = 1/fe;                     
Fse = Ts/Te;                   
Nb = 88;                       
N = Nb * Fse;                 

% Générer les bits de données aléatoires
data_bits = randi([0, 1], 1, Nb); % Générer 88 bits aléatoires

% Définition de notre polynome de CRC
polynome_generateur = 'z^24 + z^23 + z^22 + z^21 + z^20 + z^19 + z^18 + z^17 + z^16 + z^15 + z^14 + z^13 + z^12 + z^10 + z^3 + 1'; 
detector = comm.CRCDetector('Polynomial', polynome_generateur, 'InitialConditions', 0, 'DirectMethod', true);
d = comm.CRCGenerator('Polynomial', polynome_generateur, 'InitialConditions', 0, 'DirectMethod', true);   % générateur CRC

% Encoder les données pour calculer le CRC
messageWithCRC = step(d, data_bits');

% Modulation PPM
sl = zeros(1, N); 

p0 = [zeros(1, Fse/2), ones(1, Fse/2)];  
p1 = [ones(1, Fse/2), zeros(1, Fse/2)]; 

for k = 1:length(messageWithCRC)
    if messageWithCRC(k) == 0
        sl((k-1)*Fse+1:k*Fse) = p0;
    else
        sl((k-1)*Fse+1:k*Fse) = p1;
    end
end

% Ajouter du bruit
mu = 0;                             
sigma = 0.5;                        

% Générer le bruit et le redimensionner à la taille du signal modulé
bbgc = mu + sigma * randn(1, length(sl)); 

sl_bruite = sl + bbgc;              % Ajouter le bruit au signal

% Filtre adapté
filtre_adapte = fliplr(p1);
rl = conv(sl_bruite, filtre_adapte);  % Convolution avec le filtre adapté

% Échantillonnage à Ts/2
rl_echantillonne = rl(Fse:Fse/2:end-1);

% Bloc de décision
bits_recus = zeros(1, length(messageWithCRC));
for k = 1:length(messageWithCRC)
    if rl_echantillonne(2*k) - rl_echantillonne(2*k-1) < 0
        bits_recus(k) = 1;
    else
        bits_recus(k) = 0;
    end
end

%% Détection des erreurs avec CRC
[~, errorFlag] = step(detector, bits_recus'); % Vérifier le message reçu

% Afficher le résultat
if errorFlag
    disp('Le message contient des erreurs.');
else
    disp('Le message est valide.');
end

%% Tracer les résultats
figure;
subplot(3, 1, 1);
plot(sl);
title('Signal modulé sans bruit');

subplot(3, 1, 2);
plot(sl_bruite);
title('Signal modulé avec bruit');

subplot(3, 1, 3);
stem(rl_echantillonne);
title('Signal échantillonné');
