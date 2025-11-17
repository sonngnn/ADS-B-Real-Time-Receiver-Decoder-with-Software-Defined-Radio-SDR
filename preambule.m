function sp = preambule(Fse)
    s = [ones(1, Fse/2), zeros(1, Fse/2)]; % Exemple de préambule
    sp = [s, s, zeros(1, 3*Fse/2), s, s, zeros(1, 7*Fse/2)];
end
