%% RP_demo.m  —  Dynamics Regensburg e.V. | Plot Theme Demo & Test
%
%   Testet alle Funktionen des +RP Packages mit synthetischen Reifendaten.
%
% Autor: Lambo || Datum: 12.05.2026

clearvars; clc;

%% 0 — Theme aktivieren (einmal pro Session, oder in startup.m)
RP.style('dark');
c = RP.colors();

fprintf('[Demo] Font resolved: %s\n', RP.resolveFont());

%% Synthetische Reifendaten
SA_deg  = linspace(-15, 15, 300);
SR      = linspace(-0.3, 0.3, 300);
Fz_vals = [500, 1000, 1500, 2000];

mf_fy = @(a_rad, Fz) Fz .* 1.0e-3 .* ...
    sin(1.3 .* atan(10.*a_rad + 1.5.*(10.*a_rad - atan(10.*a_rad))));
mf_fx = @(k, Fz) Fz .* 0.95e-3 .* ...
    sin(1.3 .* atan(10.*k + 1.5.*(10.*k - atan(10.*k))));


%% =========================================================================
%% DEMO 1 — Lateral Force vs. Slip Angle
%% =========================================================================
[fig1, ax1] = RP.newFig( ...
    'Title',     'Lateral Force vs. Slip Angle', ...
    'Size',      [920 580], ...
    'HeaderBar', true, ...
    'Logo',      true);

for i = 1:numel(Fz_vals)
    Fy = mf_fy(deg2rad(SA_deg), Fz_vals(i)) * 1000;
    plot(ax1, SA_deg, Fy, ...
        'DisplayName', sprintf('$F_z = %d\\,\\mathrm{N}$', Fz_vals(i)));
end

xlabel(ax1, '$\alpha$ [deg]');
ylabel(ax1, '$F_y$ [N]');
legend(ax1, 'Location', 'southeast', 'Interpreter', 'latex');
xline(ax1, 0, '--', 'Color', c.axis, 'Alpha', 0.5, 'HandleVisibility', 'off');
yline(ax1, 0, '--', 'Color', c.axis, 'Alpha', 0.5, 'HandleVisibility', 'off');
xlim(ax1, [-15 15]);
RP.addLogo(ax1, 'Alpha', 0.07);

%% =========================================================================
%% DEMO 2 — Subplots 1x2: Fy + Fx
%% =========================================================================
[fig2, ax2] = RP.newFig( ...
    'Title',     '01 Tire Forces', ...
    'Size',      [1100 540], ...
    'Subplots',  [1 2], ...
    'Logo',      false);

axFy = ax2(1,1);
axFx = ax2(1,2);

for i = 1:numel(Fz_vals)
    lbl = sprintf('$F_z = %d\\,\\mathrm{N}$', Fz_vals(i));
    plot(axFy, SA_deg, mf_fy(deg2rad(SA_deg), Fz_vals(i))*1000, 'DisplayName', lbl);
    plot(axFx, SR*100, mf_fx(SR, Fz_vals(i))*1000,              'DisplayName', lbl);
end

title(axFy, 'Lateral Force');
title(axFx, 'Longitudinal Force');
xlabel(axFy, '$\alpha$ [deg]');    ylabel(axFy, '$F_y$ [N]');
xlabel(axFx, '$\kappa$ [\%]');     ylabel(axFx, '$F_x$ [N]');
legend(axFy, 'Location', 'southeast', 'Interpreter', 'latex', 'FontSize', 9);

RP.addLogo(axFy, 'Alpha', 0.07);
RP.addLogo(axFx, 'Alpha', 0.07);


%% =========================================================================
%% DEMO 3 — GGV Friction Ellipse mit Dynamics Colormap (teal)
%% =========================================================================
[fig3, ax3] = RP.newFig( ...
    'Title',     'GGV — Friction Ellipse', ...
    'Size',      [640 620], ...
    'Logo',      true);

theta = linspace(0, 2*pi, 500);
Fy_c  = mf_fy(deg2rad(8), 1000)*1000 .* sin(theta);
Fx_c  = mf_fx(0.12, 1000)*1000       .* cos(theta);
speed = abs(sin(theta));

scatter(ax3, Fy_c, Fx_c, 18, speed, 'filled', 'MarkerFaceAlpha', 0.85);
colormap(ax3, c.map.teal);

cb              = colorbar(ax3);
cb.Color        = c.axis;
ylabel(cb, 'Normalized Speed [-]', 'Interpreter', 'none', 'Color', c.text);

xlabel(ax3, '$F_y$ [N]');
ylabel(ax3, '$F_x$ [N]');
axis(ax3, 'equal');
xline(ax3, 0, '--', 'Color', c.axis, 'Alpha', 0.4, 'HandleVisibility', 'off');
yline(ax3, 0, '--', 'Color', c.axis, 'Alpha', 0.4, 'HandleVisibility', 'off');


%% =========================================================================
%% DEMO 4 — MF6.2 Fit vs. TTC Raw Data
%%   c.teal = Messdaten | c.red (#C72229) = Fit — brand highlight
%% =========================================================================
[fig4, ax4] = RP.newFig( ...
    'Title',     'MF6.2 Fit vs. TTC Raw Data', ...
    'Size',      [880 560], ...
    'Logo',      true);

rng(42);
SA_raw = SA_deg + randn(1,300)*0.4;
Fy_raw = mf_fy(deg2rad(SA_deg), 1000)*1000 + randn(1,300)*80;
Fy_fit = mf_fy(deg2rad(SA_deg), 1000)*1000;

scatter(ax4, SA_raw, Fy_raw, 12, ...
    'MarkerFaceColor', c.teal, ...
    'MarkerEdgeColor', 'none', ...
    'MarkerFaceAlpha', 0.45, ...
    'DisplayName',     'TTC Round 9 Raw');
hold(ax4, 'on');
plot(ax4, SA_deg, Fy_fit, ...
    'Color',       c.red, ...
    'LineWidth',   2.4, ...
    'DisplayName', 'MF6.2 Fit');

xlabel(ax4, '$\alpha$ [deg]');
ylabel(ax4, '$F_y$ [N]');
legend(ax4, 'Location', 'southeast', 'Interpreter', 'none');


%% =========================================================================
%% DEMO 5 — Diverging Colormap (Balance-Map, signed Residuals)
%% =========================================================================
[fig5, ax5] = RP.newFig( ...
    'Title',     'Balance Map — Diverging Colormap', ...
    'Size',      [760 560], ...
    'Logo',      false);

[X, Y] = meshgrid(linspace(-1,1,80));
Z      = sin(pi*X) .* cos(pi*Y);

surf(ax5, X, Y, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.92);
colormap(ax5, c.map.div);
view(ax5, [-35 30]);

xlabel(ax5, '$x$');
ylabel(ax5, '$y$');
zlabel(ax5, '$z$');

cb2          = colorbar(ax5);
cb2.Color    = c.axis;
ylabel(cb2, 'Signed value [-]', 'Interpreter', 'none', 'Color', c.text);


%% =========================================================================
%% Optional Export
%% =========================================================================
% outDir = fullfile(pwd, 'plots_export');
% RP.export(fig1, 'Fy_vs_SA',       'OutDir', outDir);
% RP.export(fig2, 'Fy_Fx_Subplots', 'OutDir', outDir);
% RP.export(fig3, 'GGV_Circle',     'OutDir', outDir);
% RP.export(fig4, 'MF_Fit_vs_Raw',  'OutDir', outDir);
% RP.export(fig5, 'Balance_Map',    'OutDir', outDir);

fprintf('\n[RP Demo] %d Figures erstellt.\n', 5);
fprintf('[RP]  Bg: #1B1B1B  |  Accent: #C72229  |  Font: %s\n', RP.resolveFont());
fprintf('[RP]  Reset mit: RP.style(''reset'')\n');