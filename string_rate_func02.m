% rate function representing the movement of masses on a string
%INPUTS
%t: current time
%V: system state. V = [U;dUdt] where
%   U and dUdt are n x 1 column vectors
% string_params: a struct containing the system parameters describing the string
%    string_params.n: number of masses
%    string_params.M: total mass attached to the string
%    string_params.Uf_func: function describing motion of end point
%    string_params.dUfdt_func: time derivative of Uf
%    string_params.Tf: %tension in string
%    string_params.L: %length of string
%    string_params.c: %damping coefficient
%    string_params.dx: %horizontal spacing between masses
function dVdt = string_rate_func02(t,V,string_params)
n = string_params.n; %number of masses
M = string_params.M; %total mass attached to the string
Uf_func = string_params.Uf_func; %function describing motion of end point
dUfdt_func = string_params.dUfdt_func; %time derivative of Uf
Tf = string_params.Tf; %tension in string
c = string_params.c; %damping coefficient
dx = string_params.dx; %horizontal spacing between masses
L = string_params.L;

% unpack state variable
U = V(1:n);
dUdt = V((n+1):(2*n));
Uf = Uf_func(t);
dUfdt = dUfdt_func(t);

% compute acceleration
d2Udt2 = zeros(length(U),1);
v = string_params.v;
rho = string_params.rho;
for i = 1:n

    if i == 1
        u_xx = (0 - 2*U(i) + U(i+1))/dx^2;
        ut_xx = (0 - 2*dUdt(i) + dUdt(i+1))/dx^2;

    elseif i == n
        u_xx = (U(i-1) - 2*U(i) + Uf)/dx^2;
        ut_xx = (dUdt(i-1) - 2*dUdt(i) + dUfdt)/dx^2;

    else
        u_xx = (U(i-1) - 2*U(i) + U(i+1))/dx^2;
        ut_xx = (dUdt(i-1) - 2*dUdt(i) + dUdt(i+1))/dx^2;
    end

    d2Udt2(i) = (Tf/rho)*u_xx;
end

% assemble state derivative
dVdt = [dUdt;d2Udt2];
end