clear all;
close all;
clc;

% Coordonnées de référence
REF_LON = -0.606629;
REF_LAT = 44.806884;

% Charger les trames
load("adsb_msgs.mat");
nb_trames = size(adsb_msgs, 2);

% Initialisation de la détection CRC
polynome_generateur = 'z^24 + z^23 + z^22 + z^21 + z^20 + z^19 + z^18 + z^17 + z^16 + z^15 + z^14 + z^13 + z^12 + z^10 + z^3 + 1'; 
crc_detecteur = comm.CRCDetector('Polynomial', polynome_generateur);

% Initialisation des tableaux pour longitude et latitude valides
longitudes = [];
latitudes = [];

% Boucle à travers chaque trame
for i = 1:nb_trames

    trame = adsb_msgs(:, i);
    [crc_data, crc_error] = step(crc_detecteur, trame);

    % Si pas d'erreur CRC, on traite la trame
    if crc_error == 0
        registre = bit2registre(trame); 
        
        % Afficher toutes les informations dans la console
        fprintf('Trame %d:\n', i);
        if isfield(registre, 'nom')
            fprintf('Nom de lappareil: %s\n', registre.nom);
        end
        if isfield(registre, 'adresse')
            fprintf('Adresse OACI: %s\n', dec2hex(registre.adresse));
        end
        if isfield(registre, 'altitude')
            fprintf('Altitude: %d pieds\n', registre.altitude);
        end
        if isfield(registre, 'latitude') && isfield(registre, 'longitude')
            fprintf('Latitude: %.6f, Longitude: %.6f\n', registre.latitude, registre.longitude);
        end
        if isfield(registre, 'velocity')
            fprintf('Vitesse estimée: %.2f m/s\n', registre.velocity);
        end
        fprintf('\n'); % Ligne de séparation pour chaque trame
        
        % Ajouter les coordonnées valides dans les tableaux
        if isfield(registre, 'latitude') && isfield(registre, 'longitude') && ...
           ~isempty(registre.latitude) && ~isempty(registre.longitude)
            latitudes = [latitudes, registre.latitude];
            longitudes = [longitudes, registre.longitude];
        end
    else
        disp("Erreur CRC pour la trame " + i);
    end
end

% Afficher la carte avec les positions
affiche_carte(REF_LON, REF_LAT);

% Tracer les points des avions
hold on;
plot(longitudes, latitudes, 'b-o'); % Tracé des points des avions sur la carte
hold off;
