function [y, f] = Mon_Welch(x, NFFT, Fe)

    N = length(x);
    n = floor(N/NFFT);
    f = (-NFFT/2:1:NFFT/2-1)*Fe/NFFT;
    y = zeros(1, NFFT);

    % Bouclage sur le nombre de fenêtres de taille NFFT présentes dans x
    for i = 0:n-1
        if i == n % utilisation de la périodicité pour compléter le dernier échantillon
            X = [x(i*NFFT: len) data(1: len - i*NFFT)];
        else
            X = x(i*NFFT + 1: (i+1)*NFFT);
        end

        % Valeur absolue au carré pour obtenir la DSP de la fenêtre
        y = y + abs(fft(X)).^2;

    end

    % Normalisation
    y = y / (Fe*n*NFFT);

    % DSP obtenue finale
    y = fftshift(y);

end