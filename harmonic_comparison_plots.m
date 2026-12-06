% Function that plots the approximation error of the resonant frequency of
% a vibrating strong model as a function of the number of masses.
%INPUTS: None
%OUTPUTS: None
function harmonic_comparison_plots()
    num_masses = [3, 20, 200]; % i actually don't understand this
    for i = 1:length(num_masses)
        harmonics = 10;
        harmonics_list = linspace(1,harmonics,harmonics);
        cont_string = init_string_params(300,"pulse");
        discrete_string = init_string_params(3, "pulse");
    
        % calculate resonant frequency
        for j = 1:harmonics
            discrete_freq = harmonics_list(j)*randi([1,1000],1); % calculation here
            cont_freq = harmonics_list(j); % calculation here
        end

        figure(i)
        subplot(2,1,i)
        grid on; hold on;
        subplot(harmonics, cont_freq, '.', 'Color', 'g', 'MarkerSize', 4, 'DisplayName','Continuous Model');
        subplot(harmonics, discrete_freq, '.', 'Color', 'r', 'MarkerSize', 4, 'DisplayName','Discrete Model');
        set(gca,'TickLabelInterpreter','latex', FontSize=14)
        title("Vibrating String: Model Frequency Error", Interpreter="latex", FontSize=32)
        xlabel("Number of Masses (-)", Interpreter="latex", FontSize=18);
        ylabel("Error (-)", Interpreter="latex", FontSize=18);
        legend()
    end
end