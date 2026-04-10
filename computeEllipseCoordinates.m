function [xEllipse, yEllipse, ellipseCenter] = computeEllipseCoordinates(xValues, yValues, numberOfPoints)
% computeEllipseCoordinates Compute 95% ellipse coordinates for plotting.

    if nargin < 3 || isempty(numberOfPoints)
        numberOfPoints = 200;
    end

    validateattributes(xValues, {'numeric'}, {'vector'}, mfilename, 'xValues');
    validateattributes(yValues, {'numeric'}, {'vector'}, mfilename, 'yValues');
    validateattributes(numberOfPoints, {'numeric'}, ...
        {'scalar', 'integer', '>=', 20}, mfilename, 'numberOfPoints');

    xValues = xValues(:);
    yValues = yValues(:);
    validMask = isfinite(xValues) & isfinite(yValues);
    xValues = xValues(validMask);
    yValues = yValues(validMask);

    ellipseCenter = [NaN; NaN];
    xEllipse = NaN(numberOfPoints, 1);
    yEllipse = NaN(numberOfPoints, 1);

    if numel(xValues) < 2 || numel(yValues) < 2
        return;
    end

    covarianceMatrix = cov(xValues, yValues);
    [eigenVectors, eigenValueMatrix] = eig(covarianceMatrix);
    eigenValues = max(diag(eigenValueMatrix), 0);

    ellipseCenter = [mean(xValues); mean(yValues)];
    theta = linspace(0, 2 * pi, numberOfPoints);
    unitCircle = [cos(theta); sin(theta)];
    scaleMatrix = diag(sqrt(eigenValues)) * 1.96;
    ellipsePoints = eigenVectors * scaleMatrix * unitCircle + ellipseCenter;

    xEllipse = ellipsePoints(1, :).';
    yEllipse = ellipsePoints(2, :).';
end
