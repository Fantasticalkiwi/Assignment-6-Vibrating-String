% Function that simulates the vibrating string.
%INPUTS: 
% vidflag: A boolean determining whether or not a video should be saved.
%          Set true to save video to a hard-coded path.  
%OUTPUTS: None
function traveling_waves_simulation(vidflag)
    % optional arguments that default to zero
    arguments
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
    Uf_func = string_params.Uf_func;
    L = string_params.L;
    dx = string_params.dx;
    w = string_params.w;
    rate_factor = 1/4;

    % load string_params into rate function
    func = @(t_in,V_in) string_rate_func02(t_in,V_in,string_params);

    % set initial conditions
    U0 = zeros(n,1);
    %dUdt0 = randi([-2 2],n,1);
    dUdt0 = zeros(n,1);
    V0 = [U0;dUdt0];

    % run the integration
    [tlist,Vlist] = ode45(func, tspan, V0);

    if vidflag
        %mypath1 = 'C:\Users\jshen\OneDrive - Olin College of Engineering\2026-27\MechEMath\Assignment-6-Vibrating-String\';
        mypath1 ='C:\Users\kyue\OneDrive - Olin College of Engineering\Documents\MATLAB\Numerical Methods\Assignment-6-Traversing-Wave';
        fname = sprintf('video%g.avi',modality);
        input_fname = [mypath1, fname];

        % create a videowriter, which will write frames to the animation file
        writerObj = VideoWriter(input_fname);
        writerObj.framerate = 30;
        open(writerObj); %must call open before writing any frames
    end

    % initialize the current figure and save as object
    % for plotting mode shapes, create a tiled layout
    clf
    fig1 = figure(1);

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
    fontsize(scale=1.5)

    % plot the animation
    U = Vlist(:,1:n);
    x_positions = linspace(0,dx*n+2,n+2);
    speed_y = [-3,3];
    frame_index = 1;
    tstart = tic;
    t_end = tlist(end);
    t_frame = toc(tstart);
    while t_frame <= t_end
        while tlist(frame_index) < t_frame
            frame_index = frame_index+1;
        end
        j = frame_index;
        Uf = Uf_func(tlist(j));
        y_positions = [0;U(j,:)';Uf];
        set(string, 'xdata', x_positions, 'ydata', y_positions);
        
        %short blurb showing how to find x-coord of tracking line
        %x = x-coord of tracking line, t = current time
        %c = wave speed, w = pulse width (in time), L = string length
        x = L-v*t_frame+.5*w*v;
        x = mod(x,2*L);
        if x > L
            x = 2*L - x;  
        end
        set(speed, 'xdata', ones(1,length(speed_y)) .*x, 'ydata', speed_y);
        if j == 1
            axis equal;
            axis(ax_size);
        end
        drawnow;
        t_frame = rate_factor*toc(tstart);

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