% creates a struct describing the parameters of the string system
%INPUTS:
% num_masses: an integer representing the number of masses on the string. 
%             does not include the initial (stationary) or final (driving)
%             mass.
%OUTPUTS: 
% string_params: a struct containing the system parameters describing the string
%    string_params.n: number of masses
%    string_params.M: total mass attached to the string
%    string_params.Uf_func: function describing motion of end point
%    string_params.dUfdt_func: time derivative of Uf
%    string_params.Tf: %tension in string
%    string_params.L: %length of string
%    string_params.c: %damping coefficient
%    string_params.dx: %horizontal spacing between masses
function string_params = init_string_params(num_masses, func)
    total_mass = 2;
    tension_force = 10;
    string_length = 10;
    damping_coeff = 0.001;
    dx = string_length/(num_masses+1);
    amplitude_Uf = .8;
    omega_Uf = 5;
    rho = total_mass/string_length;
    %v = wavespeed
    v = sqrt(tension_force/rho);
    string_params = struct();

    if func == "cosine"         % system rate functions
        Uf_func = @(t_in) amplitude_Uf*cos(omega_Uf*t_in);
        dUfdt_func = @(t_in) -omega_Uf*amplitude_Uf*sin(omega_Uf*t_in);
    elseif func == "pulse"      % pulse functions
        w = .4; h = 1.8;
        Uf_func = @(t) b_spline_pulse(t,w,h);
        dUfdt_func = @(t) b_spline_pulse_derivative(t,w,h);
        string_params.w = w;

    end

    % generate struct
    string_params.n = num_masses;
    string_params.M = total_mass;
    string_params.Uf = amplitude_Uf;
    string_params.Uf_func = Uf_func;
    string_params.dUfdt_func = dUfdt_func;
    string_params.Tf = tension_force;
    string_params.L = string_length;
    string_params.c = damping_coeff;
    string_params.dx = dx;
    string_params.rho = rho;
    string_params.v = v; %wavespeed
    string_params.omega_Uf = omega_Uf;
end