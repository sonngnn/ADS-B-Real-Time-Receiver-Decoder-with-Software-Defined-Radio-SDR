function [delta_t_estime, delta_f_estime, signal_synchronise] = synchronisation_temporelle_freq(signal_recu, Te, sp, delta_f_range)

    % Paramètres
    N = length(signal_recu);  % Longueur du signal reçu
    L = length(sp);  % Longueur du préambule
    num_points = N - L + 1;  % Nombre de points où calculer la corrélation
    f_sampling = 1 / Te;  % Fréquence d'échantillonnage
    t = (0:L-1) * Te;  % Temps du signal

    % Initialisation des variables
    correlation = zeros(num_points, length(delta_f_range));  % Stocker la corrélation pour chaque delta_f

    % Calculer l'énergie du préambule (normalisation)
    energie_sp = sqrt(sum(abs(sp).^2) * Te);

    % Boucle sur les décalages temporels
    for dt_prime = 1:num_points
        % Assurez-vous que dt_prime + L - 1 ne dépasse pas la taille du signal
        if dt_prime + L - 1 > N
            break;  % Arrêtez la boucle si on dépasse la taille du signal
        end

        % Extraire la portion du signal reçu pour la corrélation
        yl_segment = signal_recu(dt_prime:dt_prime + L - 1);

        % Calculer l'énergie du segment du signal reçu
        energie_yl = sqrt(sum(abs(yl_segment).^2) * Te);

        % Boucle sur les valeurs de décalage fréquentiel
        for k = 1:length(delta_f_range)
            delta_f = delta_f_range(k);

            % Ajouter la composante fréquentielle exp(j2πδf*t)
            yl_modulated = yl_segment .* exp(1j * 2 * pi * delta_f * t);

            % Corrélation normalisée
            correlation(dt_prime, k) = sum(yl_modulated .* conj(sp)) / (energie_sp * energie_yl);
        end
    end

    % Trouver les indices où la corrélation est maximale
    [~, max_index] = max(abs(correlation(:)));
    [indice_max_t, indice_max_f] = ind2sub(size(correlation), max_index);

    % Convertir cet indice en estimation du délai et du décalage en fréquence
    delta_t_estime = (indice_max_t - 1) * Te;
    delta_f_estime = delta_f_range(indice_max_f);

    % Extraire le signal synchronisé et enlever le préambule
    signal_synchronise = signal_recu(indice_max_t + L:end);  % Extraction à partir du délai estimé + préambule

    % Affichage des résultats
    disp(['Délai estimé: ', num2str(delta_t_estime), ' secondes']);
    disp(['Décalage en fréquence estimé: ', num2str(delta_f_estime), ' Hz']);
end
