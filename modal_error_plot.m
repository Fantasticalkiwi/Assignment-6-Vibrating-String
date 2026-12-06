% Function that plots the approximation error of the resonant frequency of
% a vibrating strong model as a function of the number of masses.
%INPUTS: 
% modality: An integer corresponding to the desired mode shape to plot.
%           Input zero for no comparison; input a number greater than zero
%           to see the mode shape of that number animated, in still, and
%           compared to the discrete model. 
%OUTPUTS: None
function modal_error_plot(modality)
    % optional argument that defaults to 1
    arguments
        modality (1,:) double = 1;
    end
    % initialize the variables we're working with
    num_masses = 300;
    mass_list = linspace(1,num_masses,num_masses);
    error = zeros(1,num_masses);

    % calculate resonant frequency
    for j = 1:num_masses
        % FILLER DATA
        % this calculation should involve mass and the mode shape
        discrete_freq = mass_list(j)*randi([1,1000],1)*modality; 
        % this calculation should involve the mode shape
        true_freq = mass_list(j)*modality; 

        error(j) = abs(discrete_freq - true_freq);
    end

    figure(1)
    semilogy(mass_list, error, '.', 'Color', 'r', 'MarkerSize', 4);
    grid on;
    set(gca,'TickLabelInterpreter','latex', FontSize=14)
    title("Vibrating String: Model Frequency Error", Interpreter="latex", FontSize=32)
    xlabel("Number of Masses (-)", Interpreter="latex", FontSize=18);
    ylabel("Error (-)", Interpreter="latex", FontSize=18);
end