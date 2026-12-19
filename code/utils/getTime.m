function [difftime, startingTime, temperature] = getTime(datapath, startingTime)
%GETTIME Elapsed time of each acquisition from a LabVIEW timestamp file.
%
%   [difftime, startingTime] = getTime(datapath)
%   [difftime, startingTime] = getTime(datapath, startingTime)
%   [difftime, startingTime, temperature] = getTime(...)
%
%   Reads a timestamp file written by the LabVIEW acquisition software
%   (Multisequence2D v1.6). Each entry contains date, time and AM/PM,
%   optionally followed by a temperature stamp ("Temp", value).
%
%   Inputs
%     datapath     - path of the *Timestamps.txt file
%     startingTime - (optional) datetime used as time zero. If omitted,
%                    the first timestamp in the file is used.
%
%   Outputs
%     difftime     - duration array, time since startingTime
%     startingTime - datetime used as time zero
%     temperature  - temperature values (0 if the file has none)
%
%   Revision history
%     2022-04-12  Added starting time and automatic detection of
%                 temperature stamps.
%     2023-01-05  Fixed error for files with a single time and/or
%                 temperature stamp.
%     2026-12     Translated comments; fixed English locale for AM/PM
%                 parsing so the function works on any system locale.

fid = fopen(datapath);
assert(fid > 0, 'Cannot open timestamp file: %s', datapath);
cleanup = onCleanup(@() fclose(fid));

entries = textscan(fid, '%s');
entries = entries{1};
nEntries = numel(entries);

% Check whether temperature stamps are present in the file
hasTemperature = nEntries > 3 && string(entries(4)) == "Temp";

if hasTemperature
    % Six tokens per entry: date, time, AM/PM, "Temp", ..., value
    tokens = reshape(entries, [6, nEntries/6]);
    temperatureText = tokens(6, :);
    temperature = str2double(temperatureText(:));
    tokens = tokens(1:3, :);
else
    % Three tokens per entry: date, time, AM/PM
    tokens = reshape(entries, [3, nEntries/3]);
    temperature = 0;
end

nStamps = size(tokens, 2);

% English locale is required to parse AM/PM on non-English systems
inputFormat = 'M/d/yyyy-h:mm:ss a';
toDatetime = @(n) datetime([tokens{1, n} '-' tokens{2, n} ' ' tokens{3, n}], ...
    'InputFormat', inputFormat, 'Locale', 'en_US');

firstTime = toDatetime(1);

if nargin < 2
    startingTime = firstTime;
end

difftime = repmat(seconds(0), 1, nStamps);

for n = 1:nStamps
    difftime(n) = toDatetime(n) - startingTime;
end

difftime.Format = 'hh:mm:ss';

end
