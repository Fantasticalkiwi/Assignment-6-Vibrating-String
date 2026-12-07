% Function that plots the approximation error of the resonant frequency of
% a vibrating strong model as a function of the number of masses.
%INPUTS: 
% modality: An integer corresponding to the desired mode shape to plot.
%           Input zero for no comparison; input a number greater than zero
%           to see the mode shape of that number animated, in still, and
%           compared to the discrete model. 
%OUTPUTS: None
function plot_modal_error(modality)
    % optional argument that defaults to 1
    arguments
        modality (1,:) double = 1;
    end
    % initialize the variables we're working with
    num_masses = 300;
    total_masses = num_masses+1-modality;
    mass_list = linspace(modality,num_masses,total_masses);
    error = zeros(1,total_masses);

    % calculate true frequency
    string_params = init_string_params(num_masses, "pulse");
    Tf = string_params.Tf;
    rho = string_params.rho;
    L = string_params.L;

    % calculate discrete model frequency
    for j = 1:total_masses
        % set up discrete model parameters and integration
        discrete_params = init_string_params(mass_list(j), "pulse");
        [M_mat,K_mat] = construct_2nd_order_matrices(discrete_params);
        [~,eigvals] = eig(K_mat,M_mat);
        omega_n = sqrt(diag(eigvals));
        discrete_freq = omega_n(modality);

        true_freq = sqrt(Tf/rho) * pi * j / L;
        % calculate error
        error(j) = abs(discrete_freq - true_freq)/true_freq;
    end

    figure(1)
    semilogy(mass_list, error, '.', 'Color', 'r', 'MarkerSize', 25, ...
        'DisplayName', 'Difference between Model and True Resonant Frequency');
    grid on;
    set(gca,'TickLabelInterpreter','latex', FontSize=14)
    title("Vibrating String: Model Frequency Error", Interpreter="latex", FontSize=32)
    xlabel("Number of Masses (-)", Interpreter="latex", FontSize=18);
    ylabel("Error (-)", Interpreter="latex", FontSize=18);
    legend(Interpreter="latex",Location="northeast",FontSize=24)
end