function samplingRate = EstimateSamplingRateFromMs(timeMs)
% EstimateSamplingRateFromMs Estimate sample rate from a time vector in ms.

    samplingRate = NaN;
    validateattributes(timeMs, {'numeric'}, {'vector'}, mfilename, 'timeMs');

    timeMs = double(timeMs(:));
    deltaMs = diff(timeMs);
    deltaMs = deltaMs(isfinite(deltaMs) & deltaMs > 0);

    if isempty(deltaMs)
        return;
    end

    samplingRate = 1000 ./ mean(deltaMs);
end
