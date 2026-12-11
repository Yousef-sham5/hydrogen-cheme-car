% Calibration Data (45 deg start, 07-Dec-2026)
water_level  = [25    25    37.5  40    40    50   ];  % mL
y_distance_m = [15.25 15.55 13.4  12.4  12.8  10.93];  % m
x_H2_conc = 100 - water_level;

% --- ENTER TARGET DISTANCE HERE ---
target_distance = 12; % in meters

% Average repeat runs at the same water level (needed for interp1)
[H2_u, ~, idx] = unique(x_H2_conc);
D_u = accumarray(idx(:), y_distance_m(:), [], @mean)';

% 1. Piecewise Linear Interpolation (connects the averaged dots)
req_H2_interp = interp1(D_u, H2_u, target_distance, 'linear', 'extrap');
req_water_interp = 100 - req_H2_interp;

% 2. Linear Best-Fit Trend line (uses every raw run)
p = polyfit(x_H2_conc, y_distance_m, 1);
req_H2_fit = (target_distance - p(2)) / p(1);
req_water_fit = 100 - req_H2_fit;

% Display Results in Command Window
fprintf('Target Distance: %.2f m\n', target_distance);
fprintf('--- Direct Interpolation ---\n');
fprintf('Required H2 Volume: %.2f mL\n', req_H2_interp);
fprintf('Target Water Level: %.2f mL\n\n', req_water_interp);
fprintf('--- Linear Trendline Fit ---\n');
fprintf('Required H2 Volume: %.2f mL\n', req_H2_fit);
fprintf('Target Water Level: %.2f mL\n', req_water_fit);

% Plot Calibration Curve & Target Point
figure;
plot(x_H2_conc, y_distance_m, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
hold on;
plot(H2_u, D_u, 'b-', 'LineWidth', 1);
xfit = linspace(min(x_H2_conc), max(x_H2_conc), 50);
plot(xfit, polyval(p, xfit), 'r--', 'LineWidth', 1.5);
plot(req_H2_fit, target_distance, 'gs', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
title("Hydrogen & Distance Calibration");
xlabel("Loaded Hydrogen Volume (mL)");
ylabel("Stopping Distance (m)");
legend("Measured Data", "Averaged Data", ...
    sprintf("Linear Fit (y = %.3fx + %.2f)", p(1), p(2)), ...
    sprintf("Target (%.1f m -> %.1f mL water)", target_distance, req_water_fit), ...
    'Location', 'northwest');
grid on;
