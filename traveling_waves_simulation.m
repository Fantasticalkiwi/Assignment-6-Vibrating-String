% Function that simulates the vibrating string.
%INPUTS: None
%OUTPUTS: None
function traveling_waves_simulation(modality, vidflag)
    % optional argument that defaults to off
    % if true or 1, will save video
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
    dx = string_params.dx;
    Uf_func = string_params.Uf_func;

    % load string_params into rate function
    func = @(t_in,V_in) string_rate_func01(t_in,V_in,string_params);

    % set initial conditions
    U0 = zeros(n,1);
    %dUdt0 = randi([-2 2],n,1);
    dUdt0 = zeros(n,1);
    V0 = [U0;dUdt0];
    h_ref = 0.1;
    [BT_struct, p] = init_BT("Fehlberg");
    error_desired = 1e-6;
    growth_limit = 5;
    epsilon = 1;
    
    Uf_func = string_params.Uf_func;

    % load string_params into rate function
    func = @(t_in,V_in) string_rate_func02(t_in,V_in,string_params);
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
    clf

    % initialize the current figure and save as object
    % for plotting mode shapes, create a tiled layout
    fig1 = figure(1);
    if modality > 0
        tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
        [Mtlist,Mlist,U_mode] = modal_analysis(string_params,modality,epsilon,tlist);
    end    

    % forces the video to be high-quality
    set(fig1,'units','pixels','position',[0 0 1440 1080])

    % initialize string
    U = Vlist(:,1:n);

    % set up plot styling
    nexttile(1)
    hold on; string = plot(0, 0); % do this to get the title to show
    sgtitle("String Simulation: Traversing Wave", Interpreter="latex")
    xlabel("$X$ Position (-)", Interpreter="latex");
    ylabel("$Y$ Position (-)", Interpreter="latex");
    title("Mode Plot", Interpreter="latex");
    set(gca,'TickLabelInterpreter','latex')
    if modality < 1
        % initialize the string
        string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'r', ...
            'LineWidth', 2, 'MarkerSize', 4);

    % for a modality plot, initialize a second tile
    else
        nexttile(1)
        modal_string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'r', ...
            'LineWidth', 2, 'MarkerSize', 20);

        nexttile(2)
        % plot mode shape here
        plot_string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'b', ...
            'LineWidth', 2, 'MarkerSize', 20);

        %set up plot styling
        axis equal; 
        axis(ax_size);
        xlabel("$X$ Position (-)", Interpreter="latex");
        ylabel("$Y$ Position (-)", Interpreter="latex");
        title(sprintf("Mode Shape %g",modality), Interpreter="latex");
        set(gca,'TickLabelInterpreter','latex')
    end

    %set up plot styling
    axis equal; 
    axis(ax_size);
    xlabel("$X$ Position (-)", Interpreter="latex");
    ylabel("$Y$ Position (-)", Interpreter="latex");
    title("String Simulation", Interpreter="latex")
    set(gca,'TickLabelInterpreter','latex')
    fontsize(scale=1.5)
    x_positions = linspace(0,dx*n+2,n+2);

    % plot the animation
    for j = 1:length(tlist)
        if modality < 1
            Uf = Uf_func(tlist(j));
            y_positions = [0;U(j,:)';Uf];
            set(string, 'xdata', x_positions, 'ydata', y_positions);
            if j==1
                axis equal;
                axis(ax_size);
            end
            drawnow;

        else
            nexttile(1)
            Uf = Uf_func(Mtlist(j));
            y_positions = [0;Mlist(:,j);Uf];
            set(modal_string, 'xdata', x_positions, 'ydata', y_positions);
            %axis equal;
            axis(ax_size); 
            drawnow;

            nexttile(2)
            y_positions = [0;U_mode(:,modality);0];
            set(plot_string, 'xdata', x_positions, 'ydata', y_positions);
            %axis equal;
            axis(ax_size);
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