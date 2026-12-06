%% demo_tailless_trim.m - why a tailless aircraft needs reflex camber (generic, textbook values)
% A flying wing trims with its own trailing-edge elevons. A cambered (nose-down Cm0) section needs
% trailing-edge-UP elevon to trim; that elevon also removes lift, so the wing flies at higher alpha
% and pays induced and elevon profile drag. Reflexing the aft section shifts Cm0 positive and the trim
% deflection toward zero. This demo shows the trend with a linear model; numbers are generic, not the
% study's.   Base MATLAB only.  Run:  cd demo; demo_tailless_trim
%
% Model (per radian):  CL = CLa*a + CLd*d ;  Cm_cg = Cm0 - SM*CLa*a + Cmd*d   (SM = static margin, MAC)
%                      CD = CD0 + K*CL^2 + Kd*d^2

CLa = 3.2;  CLd = 0.55;  Cmd = -0.28;          % lift slope, elevon lift and pitch power
CD0 = 0.011; K = 0.13;   Kd = 0.9;             % parasite, induced factor, elevon profile drag
CLreq = 0.25;                                  % cruise lift coefficient
SM = linspace(0.02, 0.14, 61);                 % static margin, fraction of MAC
sections = struct('name', {'cambered (Cm0 = -0.020)', 'mild reflex (Cm0 = 0.000)', 'reflexed (Cm0 = +0.012)'}, ...
                  'Cm0', {-0.020, 0.000, 0.012});

figure('Color', 'w', 'Position', [100 100 1150 420]);
tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
c = lines(numel(sections)); res = struct();
for s = 1:numel(sections)
    d = zeros(size(SM)); a = d; LD = d;
    for i = 1:numel(SM)
        A = [CLa, CLd; -SM(i) * CLa, Cmd];  b = [CLreq; -sections(s).Cm0];
        x = A \ b;  a(i) = x(1);  d(i) = x(2);
        LD(i) = CLreq / (CD0 + K * CLreq^2 + Kd * d(i)^2);
    end
    res(s).d = rad2deg(d); res(s).a = rad2deg(a); res(s).LD = LD;
    nexttile(1); hold on; plot(100 * SM, rad2deg(d), 'LineWidth', 1.8, 'Color', c(s, :));
    nexttile(2); hold on; plot(100 * SM, rad2deg(a), 'LineWidth', 1.8, 'Color', c(s, :));
    nexttile(3); hold on; plot(100 * SM, LD, 'LineWidth', 1.8, 'Color', c(s, :));
end
LDclean = CLreq / (CD0 + K * CLreq^2);
nexttile(1); yline(0, 'k:'); grid on; box on; xlabel('static margin (% MAC)'); ylabel('trim elevon (deg, + = trailing edge down)')
title('Trim elevon'); legend({sections.name}, 'Location', 'southwest', 'Box', 'off')
nexttile(2); grid on; box on; xlabel('static margin (% MAC)'); ylabel('trim angle of attack (deg)'); title('Trim angle of attack')
nexttile(3); yline(LDclean, 'k--', 'untrimmed'); grid on; box on; xlabel('static margin (% MAC)'); ylabel('L/D'); title('Trimmed lift-to-drag ratio')

i8 = find(SM >= 0.08, 1);
fprintf('At 8 %% static margin and CL %.2f:\n', CLreq);
for s = 1:numel(sections)
    fprintf('  %-28s elevon %+6.2f deg, alpha %5.2f deg, L/D %5.2f (%.0f %% of untrimmed)\n', sections(s).name, ...
        res(s).d(i8), res(s).a(i8), res(s).LD(i8), 100 * res(s).LD(i8) / LDclean);
end
% Expected: the cambered section needs several degrees of trailing-edge-up elevon and loses L/D; reflex
% brings the trim deflection close to zero at a practical static margin. More static margin always costs
% elevon, which is why tailless designs fly with small margins.
