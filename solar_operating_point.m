%% Analytical MPPT validation for the supplied simplified PV I-V model
% This script verifies the theoretical maximum-power point. It does not
% claim a switching-converter implementation.
clearvars -except P; clc;
if ~exist('P','var')
    parameters;
end

V = linspace(0,P.Voc,20001);
I = P.Isc .* (1 - 1.365e-6 .* (exp(V./(0.074011*P.Voc)) - 1));
I(I<0) = 0;
Ppv = V.*I;
[Pmax,idx] = max(Ppv);
Vmp = V(idx); Imp = I(idx);

% Current model operating point with the 12.2-ohm inverter-equivalent load.
Rload = 12.2;
[~,j] = min(abs(V - Rload.*I));
Vop = V(j); Iop = I(j); Pop = Vop*Iop;

fprintf('Theoretical MPP: Vmp = %.3f V, Imp = %.3f A, Pmax = %.3f W\n', ...
    Vmp,Imp,Pmax);
fprintf('12.2-ohm operating point: V = %.3f V, I = %.3f A, P = %.3f W\n', ...
    Vop,Iop,Pop);
fprintf('Operating-point power relative to MPP: %.2f %%\n',100*Pop/Pmax);

figure('Name','PV I-V and P-V Validation');
plot(V,I,'DisplayName','PV I-V'); hold on;
plot(V,Ppv./max(Ppv)*max(I),'DisplayName','Scaled P-V');
xlabel('PV Voltage (V)'); grid on; legend('Location','best');
title('PV operating-point / theoretical MPP validation');
