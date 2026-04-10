function h = plotThetaThetaDotTrajectory(excelFile, thetaCol, thetadotCol)
% plotThetaThetaDotTrajectory
% Plots trajectory in (theta, thetadot) plane from an Excel/CSV file.
%
% Inputs:
%   excelFile  - path to .csv/.xlsx
%   thetaCol   - column name for theta
%   thetadotCol- column name for thetadot
%   lineSpec   - e.g. 'b-' (optional)
%
% Output:
%   h - plot handle


lineSpec = 'b-';

T = readtable(excelFile);

theta    = T.(thetaCol);
thetadot = T.(thetadotCol);

h = plot(theta, thetadot, lineSpec, 'LineWidth', 1.2);

xlabel('\theta (deg)');
ylabel('\dot{\theta} (deg/s)');
grid on;
end
