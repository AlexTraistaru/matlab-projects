clear; clc; close all;

% rulam exercitiul 2 ca sa avem out si R(t)
% in cazul in care se doreste rularea direct a exercitiului 3 
run('exercitiul_2.m');

% recuperam R si t din workspace ul exercitiului 2
ts = out.x_out;
t = ts.Time;
X = ts.Data;
if ndims(X) > 2, X = squeeze(X); end
if size(X,2) ~= 54 && size(X,1) == 54, X = X.'; end

N = 9;
R = zeros(numel(t), 3, N);
for i = 1:N
    idx = (i-1)*6;
    R(:,1,i) = X(:,idx+1);
    R(:,2,i) = X(:,idx+2);
    R(:,3,i) = X(:,idx+3);
end

% soarele este corpul 1
R_sun = R(:,:,1);

% distante fata de Soare
% SSB - Solar System Barycenter, este originea din fisierele horizons,
% soarele nu sta perfect in centru
% distanta corecta pana la Soare este: d_i = norma 2 (r_i - r_Soare)
D = zeros(numel(t), N-1);
for i = 2:N
    rij = R(:,:,i) - R_sun;
    D(:,i-1) = sqrt(sum(rij.^2, 2));  % norma 2 pe linii
end

% timp in zile
t_zile = t / (24*3600);

figure('Color','w','Name','Distanta pana la Soare - 8 planete');
plot(t_zile, D, 'LineWidth', 1.2);
grid on;
xlabel('Timp [zile]');
ylabel('Distanta pana la Soare [m]');
title('Distanta celor 8 planete fata de Soare');
legend(nume(2:end), 'Location','bestoutside');

% planetele interioare: Mercur, Venus, Pamant, Marte
D_int = D(:,1:4);

figure('Color','w','Name','Distanta pana la Soare - planete interioare');
plot(t_zile, D_int, 'LineWidth', 1.2);
grid on;
xlabel('Timp [zile]');
ylabel('Distanta pana la Soare [m]');
title('Distanta planetelor interioare fata de Soare');
legend(nume(2:5), 'Location','best');
