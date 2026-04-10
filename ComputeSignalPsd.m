function [frequencyVector, powerVector] = ComputeSignalPsd(signalVector, samplingRate)
% ComputeSignalPsd Compute a one-sided PSD using Welch's method.

    frequencyVector = [];
    powerVector = [];

    if ~isfinite(samplingRate) || samplingRate <= 0
        return;
    end

    validateattributes(signalVector, {'numeric'}, {'vector'}, mfilename, 'signalVector');
    signalVector = double(signalVector(:));

    validMask = isfinite(signalVector);
    signalVector = signalVector(validMask);

    if numel(signalVector) < 8
        return;
    end

    suggestedWindow = 2 ^ floor(log2(max(16, numel(signalVector) / 4)));
    windowLength = min(max(256, suggestedWindow), numel(signalVector));
    if windowLength < 8
        return;
    end

    overlapLength = floor(windowLength / 2);
    nfft = max(256, 2 ^ nextpow2(windowLength));
    [powerVector, frequencyVector] = pwelch(signalVector, windowLength, overlapLength, nfft, samplingRate);
end
