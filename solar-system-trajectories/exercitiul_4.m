clear; clc; close all;

% rulam exercitiul 2 ca sa avem out si X(t)
run('exercitiul_2.m');

ts = out.x_out;
t = ts.Time;
X = ts.Data;
if ndims(X) > 2, X = squeeze(X); end
if size(X,2) ~= 54 && size(X,1) == 54, X = X.'; end

% indecsi corpuri in ordinea definita in initializare_date.m
idxMercur = 2;
idxPamant = 4;

% extragem pozitii r(t) pentru Mercur si Pamant
rM = X(:, (idxMercur-1)*6 + (1:3));
rE = X(:, (idxPamant-1)*6 + (1:3));

rRel = rM - rE; % pozitie relativa

x = rRel(:,1);
y = rRel(:,2);
z = rRel(:,3);

r = sqrt(x.^2 + y.^2 + z.^2); 

lambda = atan2(y, x);            
beta   = asin(z ./ r);           

% desfacem salturile de la -pi la +pi pentru un grafic mai bun
lambda_u = unwrap(lambda);

% transformam in grade 
lambda_deg = rad2deg(lambda_u);
beta_deg   = rad2deg(beta);

figure('Color','w','Name','Traiectorie Mercur');
plot(lambda_deg, beta_deg, 'LineWidth', 1.5);
grid on;
xlabel('lambda (grade)');
ylabel('beta (grade)');
title('Traiectorie Mercur');

% am mai facut inca un grafic cu lambda in functie de timp (retrograd = panta negativa)
% atunci cand panta scade inseamna retrograd 
t_zile = t/(24*3600);
figure('Color','w','Name','lambda - retrograd');
plot(t_zile, lambda_deg, 'LineWidth', 1.2);
grid on;
xlabel('Timp (zile)');
ylabel('lambda (grade)');
title('Evolutia lui lambda in timp');
