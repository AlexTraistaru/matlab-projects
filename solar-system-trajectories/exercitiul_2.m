clear; clc; close all;

%avem nevoie de datele initiale (ca sa nu mai rulez 2 fisiere, rulez direct
%aici
run('initializare_date.m');   

mdl = 'schema';
load_system(mdl);

% timpul de simulare tf = 88 de zile
set_param(mdl, 'StopTime', num2str(tf));

% rulam simularea si rezultatul este in variabila out
out = sim(mdl, 'SrcWorkspace', 'base');

% extragem vectorul de stare 
ts = out.x_out;

t = ts.Time;          
X = ts.Data;

% daca e 3D (1x54xN), il facem 2D
if ndims(X) > 2
    X = squeeze(X);
end

% il vrem ca Nx54
if size(X,2) ~= 54 && size(X,1) == 54
    X = X.';
end

fprintf('%d esantioane in timp, %d stari.\n', size(X,1), size(X,2));

% extragem traiectorii (pozitii) pentru fiecare corp
N = 9;
R = zeros(numel(t), 3, N);  

for i = 1:N
    idx = (i-1)*6;
    R(:,1,i) = X(:,idx+1);
    R(:,2,i) = X(:,idx+2);
    R(:,3,i) = X(:,idx+3);
end

% Grafic traiectorii (orbite) 
figure('Color','w','Name','Traiectorii - Sistemul Solar');
hold on; 
grid on; 
axis equal;
xlabel('Pozitie pe axa X [m]');
ylabel('Pozitie pe axa Y [m]');
title('Traiectorii (orbite)');

for i = 1:N
    plot(R(:,1,i), R(:,2,i), 'LineWidth', 1.0);
end
plot(0,0,'o','MarkerSize',8,'LineWidth',2); % originea 

% SSB - Solar System Barycenter, este originea din fisierele horizons,
% soarele nu sta perfect in centru
legend([nume; {'Origine SSB'}], 'Location','bestoutside');

% animatie
figure('Color','w','Name','Animatie - Sistemul Solar');
hold on; 
grid on; 
axis equal;
xlabel('Pozitie pe axa X [m]');
ylabel('Pozitie pe axa Y [m]');
title('Animatie - miscarea planetelor');

% urma pentru fiecare corp
al = gobjects(N,1);
mk = gobjects(N,1);

for i = 1:N
    al(i) = animatedline('LineWidth', 1.0);
    mk(i) = plot(R(1,1,i), R(1,2,i), 'o', 'MarkerSize', 6, 'LineWidth', 1.5);
end
plot(0,0,'o','MarkerSize',8,'LineWidth',2);

% pas pentru animatie (nu desenam fiecare esantion ca sa fie mai rapid)
step = max(1, floor(numel(t)/800));

for k = 1:step:numel(t)
    for i = 1:N
        addpoints(al(i), R(k,1,i), R(k,2,i));
        set(mk(i), 'XData', R(k,1,i), 'YData', R(k,2,i));
    end
    drawnow limitrate;
end
