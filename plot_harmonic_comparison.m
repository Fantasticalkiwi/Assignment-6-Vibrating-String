% Function that plots the approximation error of the resonant frequency of
% a vibrating strong model as a function of the number of masses.
%INPUTS: None
%OUTPUTS: None
function plot_harmonic_comparison()
    num_masses = [3, 20, 100, 200]; 
    figure(1)
    tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
    sgtitle("Vibrating String: Model Harmonics vs Mass", Interpreter="latex", FontSize=32)
    for i = 1:length(num_masses)
        harmonics = num_masses(i);
        harmonics_list = linspace(1,harmonics,harmonics);
        cont_params = init_string_params(300,"pulse");
        discrete_params = init_string_params(harmonics, "pulse");

        [M_mat,K_mat] = construct_2nd_order_matrices(discrete_params);
        [~,eigvals] = eig(K_mat,M_mat);
        omega_n = sqrt(diag(eigvals));
        discrete_freq = omega_n;

        v = cont_params.v;
        L = cont_params.L;
        cont_freq = v * pi * harmonics_list / L;

        if i < 3
            m = 25;
        else
            m = 15;
        end

        nexttile()
        grid on; hold on;
        plot(harmonics_list, cont_freq, '.', 'Color', 'k', 'MarkerSize', m, 'DisplayName','Continuous Model');
        plot(harmonics_list, discrete_freq, '.', 'Color', 'r', 'MarkerSize', m, 'DisplayName','Discrete Model');
        set(gca,'TickLabelInterpreter','latex', FontSize=14)
        title(sprintf("%g Masses", num_masses(i)), Interpreter="latex", FontSize = 20);
        xlabel("Harmonic Index (-)", Interpreter="latex", FontSize=18);
        ylabel("Frequency (-)", Interpreter="latex", FontSize=18);

        if (harmonics == 3)
            xlim([.9 3.1]);
        end
    end

    my_legend = legend("Continuous Model", "Discrete Model");
    my_legend.Layout.Tile = 'south';
    my_legend.ItemTokenSize(1) = 50;
    set(my_legend,"interpreter","latex","Fontsize",16,'Orientation', 'Horizontal');

    myfig = gcf();
    exportgraphics(myfig , 'harmonics vs. mass.png', 'Resolution', 600);

end