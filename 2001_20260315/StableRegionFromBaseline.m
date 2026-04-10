function out = StableRegionFromBaseline(baselineFile, alpha, thetaCol, thetadotCol)
% shadeStableRegionFromBaseline
% Shades the STABLE region in (theta, thetadot) plane using baseline SDs.
% Does NOT plot the ellipse boundary or the line itself.
%
% Inputs:
%   baselineFile - path to baseline file (.csv/.xlsx)
%   alpha        - a in Eq.3 (e.g., -0.4)
%   thetaCol     - column name for theta
%   thetadotCol  - column name for thetadot
%   gridN        - resolution of shading grid (optional, default 600)
%   grayLevel    - stable shading color [0..1] (optional, default 0.9)
%
% Output struct 'out':
%   out.theta_SD
%   out.thetadot_SD
%   out.theta0, out.thetadot0   (baseline means, for reference)
%   out.hImg (handle)

gridN = 600;
grayLevel = 0.75;

    % Read baseline
    T = readtable(baselineFile);
    theta_raw    = T.(thetaCol);
    thetadot_raw = T.(thetadotCol);

    % Baseline mean removal (reference)
    theta0    = mean(theta_raw, 'omitnan');
    thetadot0 = mean(thetadot_raw, 'omitnan');

    theta    = theta_raw    - theta0;
    thetadot = thetadot_raw - thetadot0;

    % SDs from baseline
    theta_SD    = std(theta, 'omitnan');
    thetadot_SD = std(thetadot, 'omitnan');

    % Determine full axes limits to cover
    ax = gca;
    xl = xlim(ax);
    yl = ylim(ax);

    % Build grid over FULL limits
    th  = linspace(xl(1), xl(2), gridN);
    thd = linspace(yl(1), yl(2), gridN);
    [TH, THD] = meshgrid(th, thd);

    % Eq.3 stability
    cond1 = (TH .* (THD - alpha*TH)) < 0;
    cond2 = (TH./theta_SD).^2 + (THD./thetadot_SD).^2 < 1;
    stable = cond1 | cond2;

    % Create RGB image: stable=light gray, unstable=white
    RGB = ones(gridN, gridN, 3);
    RGB(:,:,1) = RGB(:,:,1) .* (~stable) + grayLevel .* stable;
    RGB(:,:,2) = RGB(:,:,2) .* (~stable) + grayLevel .* stable;
    RGB(:,:,3) = RGB(:,:,3) .* (~stable) + grayLevel .* stable;

    % Draw as background (and keep it behind everything)
    holdState = ishold(ax);
    hold(ax, 'on');

    hImg = image(ax, th, thd, RGB);
    set(ax, 'YDir','normal');

    % Transparency: only the stable region has alpha, unstable fully transparent
    A = zeros(gridN, gridN);        % unstable -> transparent
    A(stable) = 0.35;       % stable -> light gray transparent overlay
    set(hImg, 'AlphaData', A);

    % Push image to bottom so it won't cover lines
    uistack(hImg, 'bottom');

    % ---- Outline the entire stable region (including theta=0 boundary) ----
    hold(ax,'on');

    % contour needs numeric
    stableNum = double(stable);

    [C,hB] = contour(ax, th, thd, stableNum, [0.5 0.5], 'r:', 'LineWidth', 2.5);
    % (optional) make dashes more visible
    % set(hB, 'LineStyle','--');

    % Keep shading behind, and boundary on top
    uistack(hImg, 'bottom');
    uistack(hB, 'top');

    % Re-apply axis limits so nothing changes visually
    xlim(ax, xl);
    ylim(ax, yl);


    if ~holdState, hold(ax, 'off'); end

    % Output
    out = struct();
    out.theta_SD = theta_SD;
    out.thetadot_SD = thetadot_SD;
    out.theta0 = theta0;
    out.thetadot0 = thetadot0;
    out.hImg = hImg;
end