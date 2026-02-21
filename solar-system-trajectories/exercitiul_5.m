clear; clc; close all;

% avem nevoie de datele initiale
run('initializare_date.m');

% parametri folositi:
h  = 600;       
T  = 7*24*3600; % 1 saptamana
t_rk = (0:h:T).';
nSteps = numel(t_rk);

nx = numel(X0);
X_rk = zeros(nSteps, nx);
X_rk(1,:) = X0.';

for k = 1:nSteps-1
    xk = X_rk(k,:).';

    k1 = fcn_sistem_solar(xk, G, m);
    k2 = fcn_sistem_solar(xk + (h/2)*k1, G, m);
    k3 = fcn_sistem_solar(xk + (h/2)*k2, G, m);
    k4 = fcn_sistem_solar(xk + h*k3, G, m);

    x_next = xk + (h/6)*(k1 + 2*k2 + 2*k3 + k4);
    X_rk(k+1,:) = x_next.';
end

mdl = 'schema';
load_system(mdl);

% setam stop time la T
set_param(mdl, 'StopTime', num2str(T));
out = sim(mdl, 'SrcWorkspace', 'base');

% preluam x_out din to workspace 
ts = out.x_out;
t_sim = ts.Time;
X_sim = ts.Data;

% X_sim trebuie sa fie Nx54
if ndims(X_sim) > 2
    X_sim = squeeze(X_sim);
end
if size(X_sim,2) ~= 54 && size(X_sim,1) == 54
    X_sim = X_sim.';
end
if size(X_sim,2) ~= 54
    error('X_sim nu are 54 stari, are %dx%d', size(X_sim,1), size(X_sim,2));
end

% Interpolam rezultatul Simulink pe momentele RK4 
X_sim_i = interp1(t_sim, X_sim, t_rk, 'linear', 'extrap');

N = 9;
err_pos = zeros(N,1);

for i = 1:N
    idx = (i-1)*6;
    r_rk  = X_rk(end, idx+1:idx+3);
    r_sim = X_sim_i(end, idx+1:idx+3);

    err_pos(i) = norm(r_rk - r_sim, 2);
end

fprintf('Eroare pozitie la o saptamana (RK4 vs Simulink):\n');
for i = 1:N
    fprintf('%-8s ; eroare = %.3e m\n', nume{i}, err_pos(i));
end

idxPamant = 4;
idxSoare  = 1;

idxE = (idxPamant-1)*6;
idxS = (idxSoare -1)*6;

rE_rk = X_rk(:, idxE+1:idxE+3) - X_rk(:, idxS+1:idxS+3);
rE_si = X_sim_i(:, idxE+1:idxE+3) - X_sim_i(:, idxS+1:idxS+3);

figure('Color','w','Name','Comparatie RK4 vs Simulink');
plot(rE_si(:,1), rE_si(:,2), 'LineWidth', 1.5); hold on;
plot(rE_rk(:,1), rE_rk(:,2), '--', 'LineWidth', 1.5);
grid on; 
axis equal;
xlabel('axa X (m)');
ylabel('axa Y (m)');
title('Traiectorii planetare: Simulink vs RK4');
legend('Simulink (Ex1)', sprintf('RK4 (h=%ds)', h));
