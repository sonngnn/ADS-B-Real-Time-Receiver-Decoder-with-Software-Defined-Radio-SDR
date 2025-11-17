function [registre] = bit2registre(msgWithCRC)
    % Paramètres CRC et initialisation
    poly = 'z^24 + z^23 + z^22 + z^21 + z^20 + z^19 + z^18 + z^17 + z^16 + z^15 + z^14 + z^13 + z^12 + z^10 + z^3 + 1';
    crc_check = comm.CRCDetector('Polynomial', poly);
    [data_crc, errFlag] = crc_check(msgWithCRC);

    % Structure de données pour les informations des trames
    registre = struct('adresse', [], 'format', [], 'type', [], 'altitude', [], ...
                      'timeFlag', [], 'cprFlag', [], 'latitude', [], 'longitude', []);

    if errFlag == 0
        % Extraction des champs principaux
        registre.type = bi2de(msgWithCRC(33:37)', 'left-msb'); % Type de trame (scalaire)
        registre.adresse = bi2de(msgWithCRC(9:32)', 'left-msb'); % Adresse OACI de l'appareil
        registre.format = bi2de(msgWithCRC(1:5)', 'left-msb'); % Format de trame

        % Si la trame concerne la position en vol (Type 9 à 18)
        if (9 <= registre.type && registre.type <= 18)
            registre.altitude = bi2de(msgWithCRC(41:52)', 'left-msb'); % Altitude
            registre.timeFlag = bi2de(msgWithCRC(53)', 'left-msb');    % Indicateur de temps
            registre.cprFlag = bi2de(msgWithCRC(54)', 'left-msb');     % Indicateur CPR
            registre.latitude = lat(msgWithCRC(55:71), registre.cprFlag); % Latitude
            registre.longitude = lon(msgWithCRC(72:88), registre.cprFlag, registre.latitude); % Longitude
        
        % Si la trame concerne l'identification (Type 1 à 4)
        elseif (1 <= registre.type && registre.type <= 4)
            registre.nom = btoc(msgWithCRC(41:88)); % Identification (nom de l'appareil)
        
        % Si la trame concerne la position au sol (Type 5 à 8)
        elseif (5 <= registre.type && registre.type <= 8)
            p_y = lat(msgWithCRC(55:71), registre.cprFlag);
            p_x = lon(msgWithCRC(72:88), registre.cprFlag, p_y);
            registre.position_sol = [p_x p_y]; % Position au sol (longitude, latitude)
        
        % Si la trame concerne la vitesse (Type 19)
        elseif registre.type == 19
            velocity_x = signe(msgWithCRC(46)) * (bi2de(msgWithCRC(47:56)', 'left-msb') - 1);
            velocity_y = signe(msgWithCRC(57)) * (bi2de(msgWithCRC(58:67)', 'left-msb') - 1);
            velocity_z = signe(msgWithCRC(69)) * (bi2de(msgWithCRC(70:78)', 'left-msb') - 1);
            registre.velocity = sqrt((velocity_z.^2) + (velocity_y.^2) + (velocity_x.^2)); % Vitesse
        end
    end
end

% Fonction pour décoder la latitude
function latitude = lat(s_bin_lat, bit_CPR)
    LAT = bi2de(s_bin_lat', 'left-msb'); % Conversion des bits en entier
    Nz = 15;
    Nb = 17;
    D_lat = 360 / (4 * Nz - bit_CPR);
    lat_ref = 44.806884; % Latitude de référence
    j = floor(lat_ref / D_lat) + floor(0.5 + (MOD(lat_ref, D_lat) / D_lat) - (LAT / (2^Nb)));
    latitude = D_lat * (j + (LAT / 2^Nb)); % Latitude calculée
end

% Fonction pour décoder la longitude
function longitude = lon(s_bin_long, bit_CPR, lat)
    LON = bi2de(s_bin_long', 'left-msb'); % Conversion des bits en entier
    Nlat = cprNL(lat); % Fonction pour calculer Nl (nombre de lignes de longitude)
    Nb = 17;
    if Nlat - bit_CPR > 0
        D_long = 360 / (Nlat - bit_CPR);
    elseif Nlat - bit_CPR == 0
        D_long = 360;
    end
    long_ref = -0.606629; % Longitude de référence
    m = floor(long_ref / D_long) + floor(0.5 + (MOD(long_ref, D_long) / D_long) - (LON / (2^Nb)));
    longitude = D_long * (m + (LON / 2^Nb)); % Longitude calculée
end

% Fonction MOD pour gérer les restes
function rep = MOD(a, b)
    rep = a - b * floor(a / b);
end

% Fonction pour décoder le nom de l'appareil
function chaine = btoc(s_bin)
    l = length(s_bin) / 6;
    chaine = '';
    for i = 0:l-1
        v = bi2de(s_bin(i*6+1:(i+1)*6)', 'left-msb'); % Conversion en caractères
        if v <= 26
            chaine = strcat(chaine, char(v + 64)); % Conversion en lettre
        elseif v >= 48
            chaine = strcat(chaine, char(v)); % Conversion en chiffre
        else
            chaine = strcat(chaine, 'SP'); % Espace
        end
    end
end

% Fonction pour extraire le signe
function signe = sign(a)
    if bi2de(a) == 0
        signe = 1;
    else
        signe = -1;
    end
end
