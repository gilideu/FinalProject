function ellipseArea = Ellipse95SwayArea(x, y)
% This function computes the 95% confidence ellipse area of postural sway. 
%
% Input: 
%   - x, (column vector) acceleration data in the mediolateral (ML) direction [m/s^2]
%   - y, (column vector) acceleration data in the anteroposterior (AP) direction [m/s^2]
% Output: ellipseArea, (float) value representing the 95% confidence ellipse area [m^2/s^4]

    % Calculate the covariance matrix of the two signals
    covMatrix = cov(x, y);

    % Extract eigenvalues of the covariance matrix (principal axes of the ellipse)
    eigenValues = eig(covMatrix);
    
    % Compute the 95% confidence ellipse area
    ellipseArea = pi * sqrt(prod(eigenValues)) * 1.96^2;

end

