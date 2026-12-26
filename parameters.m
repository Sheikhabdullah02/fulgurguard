%% Project parameters and engineering checks
% Simulation-only package. No physical hardware is assumed.
clearvars -except ans; clc;

mdl = 'fulgurguard';
P.Voc = 225;                 % V, PV model upper voltage limit
P.Isc = 18.10;               % A, PV model short-circuit current
P.Csc = 20e-3;               % F, supercapacitor
P.Rsc = 0.01;                % ohm, series resistance
P.Vtrip = 223.2;             % V, relay trip threshold
P.Vreset = 195.3;            % V, relay reset threshold
P.tTrip = 5e-3;              % s, sustained-overvoltage decision time
P.Pload = 3000;              % W, engineering reference load power
P.surgePeakRef = 1000;       % A reference used by the transient model

% Store in base workspace for scripts/model parameterisation.
assignin('base','P',P);

E_nom = 0.5*P.Csc*P.Voc^2;
E5 = P.Pload*P.tTrip;
Vafter = sqrt(max(P.Vtrip^2 - 2*E5/P.Csc,0));

fprintf('Supercapacitor nominal stored energy at %.1f V: %.3f J\n', ...
    P.Voc, E_nom);
fprintf('Energy required for %.1f ms at %.0f W: %.3f J\n', ...
    P.tTrip*1e3, P.Pload, E5);
fprintf('Ideal capacitor voltage after this energy extraction: %.3f V\n', ...
    Vafter);
fprintf('Parameters loaded successfully. Next step: open and run %s.slx\n', mdl);
