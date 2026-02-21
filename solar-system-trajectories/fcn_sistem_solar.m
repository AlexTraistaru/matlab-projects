% este functia din blocul matlab function
function xdot = fcn_sistem_solar(x, G, m)

x = x(:);
m = m(:);

N = 9;
xdot = zeros(6*N,1);

% Extragem pozitii si viteze 
R = zeros(3,N);
V = zeros(3,N);

for i = 1:N
    idx = (i-1)*6;
    R(:,i) = x(idx+1:idx+3);
    V(:,i) = x(idx+4:idx+6);
end

% derivata pozitiei = viteza
for i = 1:N
    idx = (i-1)*6;
    xdot(idx+1:idx+3) = V(:,i);
end

% derivata vitezei = acceleratia gravitationala
for i = 1:N
    a_i = zeros(3,1);
    r_i = R(:,i);

    for j = 1:N
        if j == i
            continue;
        end

        r_ij = R(:,j) - r_i;         
        dist = norm(r_ij, 2);        
        a_i = a_i + G * m(j) * (r_ij / (dist^3));
    end

    idx = (i-1)*6;
    xdot(idx+4:idx+6) = a_i;
end
end
