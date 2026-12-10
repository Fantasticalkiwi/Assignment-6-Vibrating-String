% Function that simulates the vibrating string.
%INPUTS: 
% modality: An integer corresponding to the desired mode shape to plot.
%           Input zero for no comparison; input a number greater than zero
%           to see the mode shape of that number animated, in still, and
%           compared to the discrete model. 
% vidflag: A boolean determining whether or not a video should be saved.
%          Set true to save video to a hard-coded path. 
%OUTPUTS: None
function string_simulation(modality, vidflag)
    % optional argument that defaults to off
    % if true or 1, will save video
    arguments
        modality (1,:) double = 0;
        vidflag (1,:) double = 0;
    end
    % hardcoded conditions that one may wish to alter
    num_masses = 20;

    % initialize string parameters
    string_params = init_string_params(num_masses, "cosine");
    
    if modality > 0
        [U_mode, string_params] = modal_analysis(string_params,modality);
    end  

    n = string_params.n;
    L = string_params.L;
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
    omega = string_params.omega_Uf;

    %change how long animation takes
    tspan = linspace(0,80*1/omega,100);
    

    % run the integration
        %[tlist,Vlist] = explicit_RK_variable_step_integration(func,tspan,V0,...
        %    h_ref,BT_struct,p,error_desired,growth_limit);

            [tlist,Vlist] = ode45(func, tspan, V0);
            tlist = tlist';
            Vlist = Vlist';
            U = Vlist(1:n,:);

        ax_size = [-1,11,min(U,[],'all')*1.1,max(U,[],'all')*1.1];


    if vidflag
        mypath1 = 'C:\Users\kyue\OneDrive - Olin College of Engineering\Documents\MATLAB\Numerical Methods\Assignment-6-Vibrating-String';%'C:\Users\jshen\OneDrive - Olin College of Engineering\2026-27\MechEMath\Assignment-6-Vibrating-String\';
        fname = sprintf('video%g.avi',modality);
        input_fname = [mypath1, fname];

        % create a videowriter, which will write frames to the animation file
        writerObj = VideoWriter(input_fname);
        open(writerObj); %must call open before writing any frames
    end

    % initialize the current figure and save as object
    % for plotting mode shapes, create a tiled layout and overwrite the
    % previous y-position list with a modal one
    clf
    fig1 = figure(1);
    if modality > 0
        tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
    end   

    % forces the video to be high-quality
    set(fig1,'units','pixels','position',[0 0 1440 1080])

    % initialize string & set up plot styling
    nexttile(1)
    hold on; 
    string = plot(0, 0, '.-', 'Color', 'k', 'MarkerEdgeColor', 'r', ...
        'LineWidth', 2, 'MarkerSize', 20);
    sgtitle("String Simulation: Actuated Endpoint", Interpreter="latex")
    xlabel("$X$ Position (-)", Interpreter="latex");
    ylabel("$Y$ Position (-)", Interpreter="latex");
    set(gca,'TickLabelInterpreter','latex')
    axis equal; 
    axis(ax_size);

    % for a modality plot, initialize a second tile
    if modality >0
        % change the title to reflect modal analysis
        sgtitle("Actuated String: Modal Comparison", Interpreter="latex")
        title(sprintf("Mode %g Animation", modality), Interpreter="latex");

        % plot mode shape on the second tile
        nexttile(2)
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

    fontsize(scale=1.5)

    % plot the animation
    x_positions = linspace(0,L,n+2);
    for j = 1:length(tlist)
        Uf = Uf_func(tlist(j));
        y_positions = [0;U(:,j);Uf];
        set(string, 'xdata', x_positions, 'ydata', y_positions);
        if j == 1
            axis equal;
            axis(ax_size);
        end
        drawnow;
            
        % compare with the mode shape if desired
        if modality > 0
            nexttile(2)
            y_positions = [0;U_mode(:,modality);0];%Uf_func(tlist(1))];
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