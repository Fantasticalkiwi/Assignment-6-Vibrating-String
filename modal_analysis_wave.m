% Function that calculates modal analysis y-positions
%INPUTS:
% string_params: a struct containing the system parameters describing the string
%    string_params.n: number of masses
%    string_params.M: total mass attached to the string
%    string_params.Uf_func: function describing motion of end point
%    string_params.dUfdt_func: time derivative of Uf
%    string_params.Tf: %tension in string
%    string_params.L: %length of string
%    string_params.c: %damping coefficient
%    string_params.dx: %horizontal spacing between masses
% modality: an integer ranging from 1 to string_params.n denoting the mode
%           to calculat
% func: the function used to compute dXdt
% tspan: a two element vector [t_start,t_end] that denotes the integration endpoints
% h_ref: the desired value of the average step size (not the actual value)
% BT_struct: a struct that contains the Butcher tableau
%            BT_struct.A: matrix of a_{ij} values
%            BT_struct.B: vector of b_i values
%            BT_struct.C: vector of c_i values
% p: how error scales with step size (error = k*hˆp)
% error_desired: the desired local truncation error at each step
% growth_limit: the highest factor the step size is allowed to grow by
%OUTPUTS:
% t_list: the vector of times, [t_start;t_1;t_2;...;.t_end] that the 
%         y_positions are approximated at
% V_list: the vector of positions, [y0', y1', y2', ..., (y_end)'] at each time 
%         step for each mass
function [Vlist, U_mode, omega_n] = modal_analysis_wave(string_params,modality,epsilon,tlist)
    % initialize parameters
    n = string_params.n;
    V_eq = zeros(n*2,1);
    L = string_params.L;
    v = string_params.v;
    m = modality;

    %resonance frequencies
    omega_n = pi*m/L*v;   
    %U_mode = X = spatial shape
    xlist = (1:n)' * string_params.dx;
    U_mode = sin(pi*m/L.*xlist);

    % calculate initial condition
    %V0 = V_eq + epsilon.*[U_mode(:,m); zeros(n,1)];

    Vlist = [];
    for i = 1:n
        %A is initial modal displacement amplitude
        %B is initial modal velocity amplitude/omega_n
        A = epsilon;
        B = 0;
        y_position = U_mode(i).*(A.*cos(omega_n.*tlist)+B.*sin(omega_n.*tlist))
        Vlist(end+1,:) = y_position;
    end
    
end







