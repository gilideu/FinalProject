%% Batch plots: (theta, thetadot) trajectories + stable region shading
% Make sure these two functions are on your MATLAB path:
%   - plotThetaThetaDotTrajectory.m
%   - StableRegionFromBaseline.m

% --- Columns / parameters ---
thetaCol_traj    = 'roll_angle_calibrated';
thetadotCol_traj = 'x_gyro_calibrated';
alpha = -0.4;

thetaCol_base    = 'Var2';
thetadotCol_base = 'Var5';

% --- Files ---
baselineFile = 'baseline1.csv';   % change if needed (full path ok)

groups = {'DelayIntermittent', 'Intermittent', 'SemiShamFeedback'};
idxList = 0:5;

% --- Loop and plot ---
for g = 1:numel(groups)
    groupName = groups{g};

    for k = idxList
        trajFile = sprintf('%s_%d.csv', groupName, k);  % e.g., Intermittent_3.csv

        figure('Name', sprintf('%s_%d', groupName, k), 'Color', 'w');
        ax = axes; %#ok<LAXES>

        % 1) Plot trajectory
        plotThetaThetaDotTrajectory(trajFile, thetaCol_traj, thetadotCol_traj);
        hold on;
        axis tight;

        % 2) Shade stability region (based on baseline SDs)
        StableRegionFromBaseline(baselineFile, alpha, thetaCol_base, thetadotCol_base);

        % Cosmetics
        title(sprintf('%s\\_%d  |  Baseline: %s', groupName, k, baselineFile), 'Interpreter','none');
        grid on;
        hold off;
    end
end

