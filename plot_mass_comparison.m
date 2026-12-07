% Function that compares discrete forms of the model at resonant 
% frequencies against a continuous form. 
%INPUTS: 
% modality: An integer corresponding to the desired mode shape to plot.
%           It must be greater than zero and less than the smallest number 
%           of masses. 
%OUTPUTS: None
function plot_mass_comparison(modality)
    % optional arguments that default to 
    arguments
        modality (1,:) double = 13;
    end

    % hardcoded conditions that one may wish to alter
    num_masses = 300;
    mass_list = [15, 30, 100, 300];
    ax_size = [-1,11,-2,2];
    tspan = linspace(0,4,1001);

    % system parameters
    string_params = init_string_params(num_masses, "pulse");
    n = string_params.n;
    Uf_func = string_params.Uf_func;
    epsilon = 1;

    % integration of the continuous model
    [tlist,~,U_mode] = modal_analysis(string_params,modality,epsilon,tspan);

    % initialize the current figure and save as object
    % for plotting mode shapes, create a tiled layout
    clf
    figure(1)
    tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

    % set up plot styling
    sgtitle(sprintf("Continuous vs Discrete Shapes for Mode %g",modality), Interpreter="latex",Fontsize=32)
    
    Uf = Uf_func(tlist(1));
    x = linspace(0,string_params.L,n+2);
    y = [0;U_mode(:,modality);Uf_func(tlist(1))];
    for i = 1:4
        % set up discrete model parameters and integration
        n_discrete = mass_list(i);
        discrete_string_params = init_string_params(n_discrete, "pulse");
        [~, Dlist] = modal_analysis(discrete_string_params,modality,epsilon,tspan);
        DU = Dlist(:,1:n);
        discrete_x = linspace(0,discrete_string_params.L,n_discrete+2);
        discrete_y = [0; DU(:,1); Uf]*sign(y(3))*sign(DU(1,1));
        
        nexttile(i)
        hold on; grid on;
        set(gca,'TickLabelInterpreter','latex', FontSize=14)
        title(sprintf("%g Masses", n_discrete), Interpreter="latex", FontSize = 20);
        xlabel("$X$ Position (-)", Interpreter="latex", FontSize=18);
        ylabel("$Y$ Position (-)", Interpreter="latex", FontSize=18);
        axis equal;
        axis(ax_size);

        plot(x, y, '-', 'Color', 'k', 'LineWidth', 4, 'DisplayName', 'Continuous Model');
        plot(discrete_x, discrete_y, '.-', 'Color', 'r', 'MarkerEdgeColor', ...
            'r', 'LineWidth', 2, 'MarkerSize', 20, 'DisplayName', 'Discrete Model')
    end

    my_legend = legend();
    my_legend.Layout.Tile = 'south';
    my_legend.ItemTokenSize(1) = 50;
    set(my_legend,"interpreter","latex","Fontsize",16,'Orientation', 'Horizontal');
end