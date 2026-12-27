%% Does the solar array recover once the arresters behave like real ones?
% The same circuit as fulgurguard.slx, solved directly, with two changes: a
% bypass diode sits across the array, and each arrester follows a varistor curve, I = 1 mA * (V / V1mA)^30, so it stops
% conducting when the surge has passed. Runs in MATLAB and in Octave.
% shortcut: arrester lead inductance is left out, add it before choosing real parts.
Voc = 225; Isc = 18.10; Rload = 12.2;      % array and load, as in parameters.m
Csc = 20e-3; Rsc = 0.01;                   % supercapacitor
C1 = 1e-6; C2 = 1e-6; L = 10e-6; Rl = 0.01; % stray capacitance and the cable between stages
Vfirst = 360; Vsecond = 300;               % arrester voltage at 1 mA, both above Voc

pv    = @(v) Isc * (1 - 1.365e-6 * (exp(min(v, 2*Voc) / (0.074011*Voc)) - 1));
diode = @(v) max(-v, 0) / 0.01;           % bypass diode: stops the array swinging below zero
mov   = @(v, v1) 1e-3 * sign(v) .* (abs(v) / v1).^30;
shape = @(t) (exp(-t/18.1e-6) - exp(-t/6.0e-6)) .* (t > 0); % close to an 8/20 us surge
tt = linspace(0, 1e-4, 5001); scale = 1 / max(shape(tt));

% Start from the steady state: the array feeding the load.
V0 = fzero(@(v) max(pv(v), 0) - v/Rload, [100 Voc]);
peaks = [1 5 10 20] * 1e3;
fprintf('Before the surge: %.1f V\n', V0);
fprintf('Surge     Array peak   Inverter peak   Array 50 ms later\n');
figure('visible', 'off', 'position', [0 0 900 480]); hold on;
for k = 1:numel(peaks)
    surge = @(t) peaks(k) * scale * shape(t - 1e-3);
    f = @(t, y) [ (max(pv(y(1)), -1e3) + surge(t) + diode(y(1)) - mov(y(1), Vfirst) - y(2)) / C1
                  (y(1) - y(3) - Rl*y(2)) / L
                  (y(2) - y(3)/Rload - mov(y(3), Vsecond) - (y(3) - y(4))/Rsc) / C2
                  (y(3) - y(4)) / Rsc / Csc ];
    opts = odeset('RelTol', 1e-5, 'AbsTol', 1e-4, 'MaxStep', 2e-4);
    y0 = [V0 + Rl*V0/Rload; V0/Rload; V0; V0];
    [t1, y1] = ode15s(f, [0 1e-3], y0, opts);
    [t2, y2] = ode15s(f, [1e-3 1.2e-3], y1(end,:)', odeset(opts, 'MaxStep', 5e-7));
    [t3, y3] = ode15s(f, [1.2e-3 51e-3], y2(end,:)', opts);
    t = [t1; t2; t3]; y = [y1; y2; y3];
    fprintf('%4.0f kA    %5.0f V      %5.0f V         %5.1f V\n', peaks(k)/1e3, max(y(:,1)), max(y(:,3)), y(end,1));
    assert(min(y(:,1)) > -20, 'The array swung below zero.');
    assert(abs(y(end,1) - V0) < 0.1 * V0, 'The array did not recover.');
    if peaks(k) == 5e3
        after = t > 1.001e-3;
        plot((t(after) - 1e-3)*1e3, y(after,1), 'Color', [.06 .45 .56], 'LineWidth', 2, 'DisplayName', 'Solar array');
        plot((t(after) - 1e-3)*1e3, y(after,3), 'Color', [.85 .41 .16], 'LineWidth', 2, 'DisplayName', 'Inverter side');
    end
end
set(gca, 'XScale', 'log'); xlim([1e-3 50]); grid on; legend('Location', 'northeast');
xlabel('Time after the surge starts (ms)'); ylabel('Voltage (V)');
print(fullfile(fileparts(mfilename('fullpath')), 'figures', 'surge-recovery.png'), '-dpng', '-r150');
