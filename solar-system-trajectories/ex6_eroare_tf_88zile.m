
% Eroare pozitie:  err_r(i) = || r_i_sim(tf) - r_i_ref(tf) ||_2
% Eroare viteza:   err_v(i) = || v_i_sim(tf) - v_i_ref(tf) ||_2
% -------------------------------------------------------------------------

clear; clc; close all;
% avem nevoie de datele initiale
run('initializare_date.m');

mdl = 'schema';
load_system(mdl);
set_param(mdl, 'StopTime', num2str(tf));
out = sim(mdl, 'SrcWorkspace', 'base');

ts = out.x_out;
X = ts.Data;
if ndims(X) > 2, X = squeeze(X); end
if size(X,2) ~= 54 && size(X,1) == 54, X = X.'; end

x_tf = X(end,:).';   % stare la tf 

N = 9;
err_r = zeros(N,1);
err_v = zeros(N,1);

for i = 1:N
    idx = (i-1)*6;

    r_sim = x_tf(idx+1:idx+3);
    v_sim = x_tf(idx+4:idx+6);

    r_ref = R_ref(:,i);
    v_ref = V_ref(:,i);

    if any(isnan(r_ref)) || any(isnan(v_ref))
        err_r(i) = NaN;
        err_v(i) = NaN;
        continue;
    end

    err_r(i) = norm(r_sim - r_ref, 2);
    err_v(i) = norm(v_sim - v_ref, 2);
end

fprintf('Erori fata de Horizons la 88 zile:\n');
for i = 1:N
    fprintf('%-7s - eroare pozitie = %.3e m ; eroare viteza = %.3e m/s\n', nume{i}, err_r(i), err_v(i));
end

figure('Color','w','Name','Eroare pozitie');
bar(err_r);
grid on;
set(gca,'XTick',1:N,'XTickLabel',nume);
xtickangle(45);
ylabel('pozitie [m]');
title('Eroare pozitie');

figure('Color','w','Name','Eroare viteza');
bar(err_v);
grid on;
set(gca,'XTick',1:N,'XTickLabel',nume);
xtickangle(45);
ylabel('viteza [m/s]');
title('Eroare viteza');
