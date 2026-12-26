%% Supercapacitor sizing/energy justification
clearvars -except P; clc;
if ~exist('P','var')
    parameters;
end

E_nom = 0.5*P.Csc*P.Vtrip^2;
E_reset = 0.5*P.Csc*P.Vreset^2;
dE = E_nom-E_reset;
E5 = P.Pload*P.tTrip;
V_after = sqrt(max(P.Vtrip^2 - 2*E5/P.Csc,0));

fprintf('C = %.4g F\n',P.Csc);
fprintf('Energy at trip threshold: %.3f J\n',E_nom);
fprintf('Energy at reset threshold: %.3f J\n',E_reset);
fprintf('Available energy between thresholds: %.3f J\n',dE);
fprintf('5-ms load energy at %.0f W: %.3f J\n',P.Pload,E5);
fprintf('Ideal capacitor voltage after 5-ms extraction: %.3f V\n',V_after);
if dE >= E5
    fprintf('CHECK: 20 mF provides enough ideal energy for the 5-ms reference event.\n');
else
    fprintf('CHECK: capacitance is insufficient for the chosen reference event.\n');
end
