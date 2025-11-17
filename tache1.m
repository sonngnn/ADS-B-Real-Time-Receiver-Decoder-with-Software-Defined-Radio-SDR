clear all
close all
clc

%% Sous tâches 1, 2 et 3

% Ces sous-tâches théoriques ont été réalisées sur papier.

%% Sous-tâches 4 et 5

clear all
close all
clc

Ts = 10^-6;
fe = 20*10^6;
Te = 1/fe;
Fse = Ts/Te;

b = [1 0 0 1 0];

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

sl_bruite = sl + bbgc;

filtre_adapte = fliplr(p1);
rl = conv(sl_bruite, filtre_adapte);

% On échantillonne à Ts/2
rl_echantillonne = rl(Fse:Fse/2:end-1);

% Bloc de décision
bits_recus = zeros(1, length(b));
for k = 1:length(b)
    if rl_echantillonne(2*k) - rl_echantillonne(2*k-1) < 0
        bits_recus(k) = 1;
    else
        bits_recus(k) = 0;
    end
end

figure;
subplot(3,1,1);
plot(sl);
title('Signal sans bruit');

subplot(3,1,2);
plot(rl);
title('Signal filtré avec le filtre adapté');

subplot(3,1,3)
stem(Fse:Fse/2:5*Fse+Fse/2, rl_echantillonne)
xlim([0,120])


%% Sous-tâche 6 et 7

% Définition de nos variables
Nb = 1000;  
Ts = 10^-6;
fe = 20*10^6;
Te = 1/fe;
Fse = Ts/Te;
sigA2 = 1;
Eg = 10; %Nous avons calculé l'intégrale du module du signal au carré

N = Nb * Fse;

p0 = [zeros(1, Fse/2), ones(1, Fse/2)];  
p1 = [ones(1, Fse/2), zeros(1, Fse/2)];

% Création de notre signal
sl = zeros(1, Nb * Fse);
b = randi([0, 1], 1, Nb);

% Modulation PPM
for k = 1:length(b)
    if b(k) == 0
        sl((k-1)*Fse+1:k*Fse) = p0;
    else
        sl((k-1)*Fse+1:k*Fse) = p1;
    end
end

Eb_N0_dB = 0:1:10;  % Valeurs de Eb/N0 en dB
Eb_N0 = 10.^(Eb_N0_dB/10);

TEB_simule = zeros(1,length(Eb_N0));
TEB_theorique = zeros(size(Eb_N0_dB)); 

sigma2 = (sigA2 * Eg) ./ (2*Eb_N0); 

Pb = 0.5 * erfc(sqrt(Eb_N0));

for i = 1:length(Eb_N0)

    nb_erreurs = 0;
    bits_totaux = 0;

    while nb_erreurs < 100
            
        % Création d'un BBGC
        bbgc = sqrt(sigma2(i)) * randn(1, N);
        
        % Bruitage du signal
        sl_bruite = sl + bbgc;
        
        % Filtre adapté
        filtre_adapte = fliplr(p1);
        rl = conv(sl_bruite, filtre_adapte);
        
        % On échantillonne à Ts/2
        rl_downsampled = rl(Fse:Fse/2:end-1);
        
        % Décision sur les bits reçus
        bits_recus = zeros(1, Nb);
        for k = 1:Nb
            if rl_downsampled(2*k) - rl_downsampled(2*k-1) < 0
                bits_recus(k) = 1;
            else
                bits_recus(k) = 0;
            end
        end
    
        erreurs = sum(b ~= bits_recus);
        nb_erreurs = nb_erreurs + erreurs;
        bits_totaux = bits_totaux + Nb;

        % Debugging output
        disp(['Iteration ', num2str(i), ', nb_erreur: ', num2str(nb_erreurs)]);
    
    end

    % Calcul du TEB pour cette valeur de Eb/N0
    TEB_simule(i) = nb_erreurs / bits_totaux;
end

figure;
semilogy(Eb_N0_dB, TEB_simule, '-o'); 
hold on;
semilogy(Eb_N0_dB, Pb, 'r-');
xlabel('Eb/N0 (dB)');
ylabel('TEB');
title('Comparaison du TEB simulé et théorique');
legend('TEB simulé', 'TEB théorique');


