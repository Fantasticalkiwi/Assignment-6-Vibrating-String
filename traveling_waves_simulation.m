% Function that simulates the vibrating string.
%INPUTS: 
% modality: An integer corresponding to the desired mode shape to plot.
%           Input zero for no comparison; input a number greater than zero
%           to see the mode shape of that number animated, in still, and
%           compared to the discrete model. 
% vidflag: A boolean determining whether or not a video should be saved.
%          Set true to save video to a hard-coded path.  
%OUTPUTS: None
function traveling_waves_simulation(modality, vidflag)
    % optional arguments that default to zero
    arguments
        modality (1,:) double = 0;
        vidflag (1,:) double = 0;
    end

    % hardcoded conditions that one may wish to alter
    num_masses = 300;
    ax_size = [-1,15,-2,2];
    tspan = linspace(0,4,1001);

    % initialize string parameters
    string_params = init_string_params(num_masses, "pulse");
    n = string_params.n;
    v = string_params.v;
    dx = string_params.dx;
    Uf_func = string_params.Uf_func;
    L = string_params.L;

    % load string_params into rate function
    func = @(t_in,V_in) string_rate_func02(t_in,V_in,string_params);

    % set initial conditions
    U0 = zeros(n,1);
    %dUdt0 = randi([-2 2],n,1);
    dUdt0 = zeros(n,1);
    V0 = [U0;dUdt0];
    epsilon = 1;

    % run the integration
    [tlist,Vlist] = ode45(func, tspan, V0);

    if vidflag
        %mypath1 = 'C:\Users\jshen\OneDrive - Olin College of Engineering\2026-27\MechEMath\Assignment-6-Vibrating-String\';
        mypath1 ='C:\Users\kyue\OneDrive - Olin College of Engineering\Documents\MATLAB\Numerical Methods\Assignment-6-Traversing-Wave';
        fname = sprintf('video%g.avi',modality);
        input_fname = [mypath1, fname];

        % create a videowriter, which will write frames to the animation file
        writerObj = VideoWriter(input_fname);
        open(writerObj); %must call open before writing any frames
    end

    % initialize the current figure and save as object
    % for plotting mode shapes, create a tiled layout
    clf
    fig1 = figure(1);
    if modality > 0
        tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

        [tlist,Vlist,U_mode] = modal_analysis(string_params,modality,epsilon,tlist);
        Vlist = Vlist';
        tlist = tlist';

        % set up discrete model parameters and integration
        n_discrete = 5;
        discrete_string_params = init_string_params(n_discrete, "pulse");
        discrete_dx = discrete_string_params.dx;
        discrete_x = linspace(0,discrete_dx*n_discrete+2,n_discrete+2);
        [Dlist, DU_mode, D_omegan] = modal_analysis_wave(discrete_string_params,modality,epsilon,tlist);
    end    

    % forces the video to be high-quality
    set(fig1,'units','pixels','position',[0 0 1440 1080])

    % set up plot styling
    nexttile(1)
    hold on; 
    string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'g', ...
        'LineWidth', 2, 'MarkerSize', 4);
    speed = plot(0, 0, '.-', 'Color', 'b', 'LineWidth', 2, 'MarkerSize', 4);
    sgtitle("String Simulation: Traversing Wave", Interpreter="latex")
    xlabel("$X$ Position (-)", Interpreter="latex");
    ylabel("$Y$ Position (-)", Interpreter="latex");
    set(gca,'TickLabelInterpreter','latex')
    legend("String", "Speed Line")
    axis equal;
    axis(ax_size);

    % for a modality plot, initalize a second and third tile
    if modality > 0
        sgtitle(sprintf("Continuous vs Discrete Shapes for Modality %g",modality), Interpreter="latex")
        title(sprintf("Mode %g Animation", modality), Interpreter="latex");

        % discrete model mode
        nexttile(2)
        discrete_string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'r', ...
            'LineWidth', 2, 'MarkerSize', 20);
        axis equal; 
        axis(ax_size);
        xlabel("$X$ Position (-)", Interpreter="latex");
        ylabel("$Y$ Position (-)", Interpreter="latex");
        title(sprintf("Mode Shape %g",modality), Interpreter="latex");
        set(gca,'TickLabelInterpreter','latex')

        % mode shape
        nexttile(3)
        plot_string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'b', ...
            'LineWidth', 2, 'MarkerSize', 20);
        axis equal; 
        axis(ax_size);
        xlabel("$X$ Position (-)", Interpreter="latex");
        ylabel("$Y$ Position (-)", Interpreter="latex");
        title(sprintf("Mode Shape %g at frequency %g rad/s",modality, D_omegan), Interpreter="latex");
        set(gca,'TickLabelInterpreter','latex')
    end

    fontsize(scale=1.5)

    % plot the animation
    U = Vlist(:,1:n);
    x_positions = linspace(0,dx*n+2,n+2);
    speed_y = linspace(-2,2,length(x_positions));
    offset = b_spline_pulse(.2,.4,1.8); %offset
    speed_x = L - v.*tlist;
    for j = 1:length(tlist)
        Uf = Uf_func(tlist(j));
        y_positions = [0;U(j,:)';Uf];
        set(string, 'xdata', x_positions, 'ydata', y_positions);

        set(speed, 'xdata', ones(1,length(y_positions)) .*speed_x(j) - offset, 'ydata', speed_y);
        if j == 1
            axis equal;
            axis(ax_size);
        end
        drawnow;

        if modality > 0                        
            nexttile(2)
            y_positions = [0;Dlist(:,j);Uf_func(tlist(j))];
            set(discrete_string, 'xdata', discrete_x, 'ydata', y_positions);
            if j == 1
                axis equal;
                axis(ax_size);
            end
            drawnow;

            nexttile(3)
            y_positions = [0;DU_mode(:,modality);Uf_func(tlist(1))];
            set(plot_string, 'xdata', x_positions, 'ydata', y_positions);
            if j == 1
                axis equal;
                axis(ax_size);
            end
            drawnow;
        end

        if vidflag
            %capture a frame (what is currently plotted)
            current_frame = getframe(fig1);
            %write the frame to the video
            writeVideo(writerObj,current_frame);
            if length(tlist) == j
                %must call close after all frames are written to save the video
                close(writerObj);
            end
        end
    end
end