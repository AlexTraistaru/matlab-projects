% in acest fisier ne initializam datele cu care vom lucra mai departe

% extragem G*m care este dat in km^3/s^2 si il convertim in SI, adica m^3/s^2
% masa m o calculam, stim cat este G si G*m
% starea initiala la t0: r_i(t0), v_i(t0) (m, m/s)
% starea de referinta la tf=88 zile: r_i(tf), v_i(tf) (m, m/s)

% ne construim vectorul de stare initial X0, un vector 54x1: 9 corpuri * 6
% valori (3 pentru pozitie si 3 pentru viteza) = 54

% semnale pentru Simulink: x0_sim, G_sim, m_sim

% G - constanta gravitationala 
% m - masele corpurilor
% nume - numele corpurilor 
% X0 - stare initiala 
% R0,V0 - pozitii/viteze initiale 
% R_ref,V_ref - pozitii/viteze de referinta la 88 de zile
% tf - timpul final (88 de zile)

clear; clc; close all;

G = 6.6743e-11;
fisiere = {
    'horizons_results - Soare.txt',   'Soare';
    'horizons_results - Mercur.txt',  'Mercur';
    'horizons_results - Venus.txt',   'Venus';
    'horizons_results - Pamant.txt',  'Pamant';
    'horizons_results - Marte.txt',   'Marte';
    'horizons_results - Jupiter.txt', 'Jupiter';
    'horizons_results - Saturn.txt',  'Saturn';
    'horizons_results - Uranus.txt',  'Uranus';
    'horizons_results - Neptun.txt',  'Neptun'
};
tf = 88*24*3600; % 88 de zile in secunde

% data de referinta (30 decembrie 2025 + 88 de zile)
data_ref = '2026-Mar-28';

N = size(fisiere,1);
nume = cell(N,1);
m = zeros(N,1); 
R0 = zeros(3,N);      
V0 = zeros(3,N);     
R_ref = nan(3,N);        
V_ref = nan(3,N);        

for i = 1:N
    fname = fisiere{i,1};
    nume{i} = fisiere{i,2};
    txt = fileread(fname);

    % incercam sa cautam G*m in fisiere dupa un anumit pattern
    gm_pattern = 'GM[^=]*=\s*([-\d\.E\+]+)';      
    gm_tokens  = regexp(txt, gm_pattern, 'tokens', 'once');
   
    Gm_km3s2 = str2double(gm_tokens{1});  % in km^3/s^2
    Gm_SI    = Gm_km3s2 * 1e9; % il convertim la SI in m^3/s^2

    m(i) = Gm_SI / G;                     

    % extragem datele utile, timp, pozitie si viteza care sunt intre 2
    % marcaje:
    soe_idx = strfind(txt, '$$SOE'); % start of ephemeris, inceputul
    eoe_idx = strfind(txt, '$$EOE'); % end of ephemeris, sfarsitul
    eph = txt(soe_idx(1):eoe_idx(1));

    % extragem informatiile: data + coordonatele pozitiei corpului + componentele vitezei corpului, dupa un anumit pattern 
    line_pattern = [ ...
    '(\d{4}-[A-Z][a-z]{2}-\d{2}\s\d{2}:\d{2}:\d{2}\.\d{4}).*?TDB\s*[\r\n]+' ...
    '.*?X\s*=\s*([-\d\.E\+]+).*?Y\s*=\s*([-\d\.E\+]+).*?Z\s*=\s*([-\d\.E\+]+)\s*[\r\n]+' ...
    '.*?VX\s*=\s*([-\d\.E\+]+).*?VY\s*=\s*([-\d\.E\+]+).*?VZ\s*=\s*([-\d\.E\+]+)' ...
];

    tokens = regexp(eph, line_pattern, 'tokens');
   
    % prima linie = t0
    first = tokens{1};
    R0(:,i) = [str2double(first{2}); str2double(first{3}); str2double(first{4})] * 1000; % km -> m
    V0(:,i) = [str2double(first{5}); str2double(first{6}); str2double(first{7})] * 1000; % km/s -> m/s

    % Cautam linia pentru data de referinta (peste 88 de zile)
    gasit = false;
    for k = 1:numel(tokens)
        row = tokens{k};
        if contains(row{1}, data_ref)
            R_ref(:,i) = [str2double(row{2}); str2double(row{3}); str2double(row{4})] * 1000;
            V_ref(:,i) = [str2double(row{5}); str2double(row{6}); str2double(row{7})] * 1000;
            gasit = true;
            break;
        end
    end
    if ~gasit
        warning('nu am gasit');
    end

    fprintf('%-7s - Gm=%.3e ; m=%.3e kg\n', nume{i}, Gm_SI, m(i));
end

% X0 - vectorul de stari initiale
X0 = zeros(6*N,1);
for i = 1:N
    idx = (i-1)*6;
    X0(idx+1:idx+3) = R0(:,i);
    X0(idx+4:idx+6) = V0(:,i);
end

% semnalele pentru blocurile from workspace
% X0 este un vector 54x1, dar x0_sim o sa fie 54x2 (la fel si la G si m), pentru a putea descrie
% un semnal pe intreg intervalul [0, tf], astfel avem o valoare la t=0 si o
% alta valoare la t=tf
x0_sim = timeseries([X0.'; X0.'], [0; tf]);
G_sim  = timeseries([G; G], [0; tf]);
m_sim  = timeseries([m.'; m.'], [0; tf]);
