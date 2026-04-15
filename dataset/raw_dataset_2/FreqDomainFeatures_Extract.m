clc; clear;

% =========================
% Parameters
% =========================
Fs = 1000;  % Sampling frequency (Hz)
data_folder = pwd;     % 🔥 Current folder
out_csv = 'Frequency_Features_Only.csv';

velocities = 20:20:100;
channels = {'1c','2c','3c','4c','5c'};

% =========================
% Build prefix + condition mapping
% =========================
prefixes = {};
conditions = {};

% HR1..HR10 -> F0
for i = 1:10
    prefixes{end+1}   = sprintf('HR%d', i);
    conditions{end+1} = 'F0';
end

% F11R1..F11R10 -> F1_L1
for i = 1:10
    prefixes{end+1}   = sprintf('F11R%d', i);
    conditions{end+1} = 'F1_L1';
end

% F12R1..F12R10 -> F1_L2
for i = 1:10
    prefixes{end+1}   = sprintf('F12R%d', i);
    conditions{end+1} = 'F1_L2';
end

% F22R1..F22R10 -> F2_L1
for i = 1:10
    prefixes{end+1}   = sprintf('F22R%d', i);
    conditions{end+1} = 'F2_L1';
end

% F23R1..F23R10 -> F2_L2
for i = 1:10
    prefixes{end+1}   = sprintf('F23R%d', i);
    conditions{end+1} = 'F2_L2';
end

% F24R1..F24R10 -> F2_L3
for i = 1:10
    prefixes{end+1}   = sprintf('F24R%d', i);
    conditions{end+1} = 'F2_L3';
end

% F25R1..F25R10 -> F2_L4
for i = 1:10
    prefixes{end+1}   = sprintf('F25R%d', i);
    conditions{end+1} = 'F2_L4';
end

cond_map = containers.Map(prefixes, conditions);

% =========================
% Initialize output table
% =========================
feature_table = table();
processed = 0;

% =========================
% Process ONLY controlled filenames
% =========================
for p = 1:numel(prefixes)
    prefix = prefixes{p};
    cond_label = cond_map(prefix);

    for v = velocities
        for c = 1:numel(channels)

            file_name = sprintf('%s_v%d_%s.csv', prefix, v, channels{c});
            file_path = fullfile(data_folder, file_name);

            if ~isfile(file_path)
                continue;   % Skip silently
            end

            try
                data_raw = readmatrix(file_path);
                if isempty(data_raw)
                    continue;
                end

                % Use first column
                x = data_raw(:,1);
                x = x - mean(x);

                % FFT
                L = length(x);
                Y = fft(x);
                P2 = abs(Y/L);
                P1 = P2(1:floor(L/2)+1);
                if numel(P1) > 2
                    P1(2:end-1) = 2*P1(2:end-1);
                end
                f = (Fs*(0:floor(L/2))/L)';

                % PSD normalization
                psd = P1.^2;
                psd_norm = psd/(sum(psd)+eps);

                % Features
                SpectralEntropy  = -sum(psd_norm .* log2(psd_norm + eps));
                SpectralFlatness = geomean(P1 + eps)/(mean(P1)+eps);
                MeanFreq         = sum(f .* psd_norm);
                FreqVariance     = sum((f - MeanFreq).^2 .* psd_norm);
                FFT_Peak         = max(P1);

                % Append
                feature_table = [feature_table; table( ...
                    SpectralEntropy, SpectralFlatness, MeanFreq, FreqVariance, FFT_Peak, ...
                    {cond_label}, {prefix}, v, {channels{c}}, {file_name}, ...
                    'VariableNames', {'SpectralEntropy','SpectralFlatness','MeanFreq', ...
                                      'FreqVariance','FFT_Peak','Condition','Prefix','Velocity','Channel','FileName'})];

                processed = processed + 1;
                fprintf("Processed: %s\n", file_name);

            catch ME
                fprintf("ERROR %s: %s\n", file_name, ME.message);
            end
        end
    end
end

% =========================
% Save
% =========================
writetable(feature_table, out_csv);

fprintf("\nDONE. Total processed files: %d\n", processed);
fprintf("Output saved as: %s\n", fullfile(data_folder, out_csv));


% clc; clear;
% 
% % Parameters
% fs = 1000;  % Sampling frequency in Hz
% data_folder = 'J:\DEEP SINGH\PhD_Robot Data\Current_Raw\New_PCA_Implementation'; % <<< UPDATE THIS TO YOUR FOLDER
% files = dir(fullfile(data_folder, '*.csv'));
% 
% % Initialize result table
% feature_table = table();
% 
% % Loop through each file
% for k = 1:length(files)
%     file_name = files(k).name;
%     file_path = fullfile(data_folder, file_name);
% 
%     try
%         % Read single-column data without headers
%         data_raw = readmatrix(file_path);
%         if isempty(data_raw)
%             warning("⚠️ Skipped empty file: %s", file_name);
%             continue;
%         end
% 
%         % Use first column
%         x = data_raw(:, 1);
%         x = x - mean(x); % Remove DC component
% 
%         % FFT
%         L = length(x);
%         Y = fft(x);
%         P2 = abs(Y / L);
%         P1 = P2(1:floor(L/2)+1);
%         P1(2:end-1) = 2*P1(2:end-1);
%         f = (fs*(0:floor(L/2)) / L)';
% 
%         % PSD normalization
%         psd = P1.^2;
%         psd_norm = psd / (sum(psd) + eps);
% 
%         % Feature Calculation
%         SpectralEntropy  = -sum(psd_norm .* log2(psd_norm + eps));
%         SpectralFlatness = geomean(P1 + eps) / (mean(P1) + eps);
%         MeanFreq         = sum(f .* psd_norm);
%         FreqVariance     = sum((f - MeanFreq).^2 .* psd_norm);
%         FFT_Peak         = max(P1);
% 
%         % Extract condition and velocity from filename
%         parts = split(file_name, {'_', '.'});
%         condition = parts{1};  % e.g., F25R10
%         velocity_match = regexp(file_name, 'v(\d+)', 'tokens');
%         velocity = str2double(velocity_match{1});
% 
%         % Append to table
%         feature_table = [feature_table; table( ...
%             SpectralEntropy, SpectralFlatness, MeanFreq, FreqVariance, FFT_Peak, ...
%             {condition}, velocity, {file_name}, ...
%             'VariableNames', {'SpectralEntropy','SpectralFlatness','MeanFreq', ...
%                               'FreqVariance','FFT_Peak','Condition','Velocity','FileName'})];
% 
%         fprintf("✅ Processed: %s\n", file_name);
% 
%     catch ME
%         fprintf("❗ ERROR %s: %s\n", file_name, ME.message);
%     end
% end
% 
% % Save results
% writetable(feature_table, 'Frequency_Features_Only.csv');
% fprintf("\n🎯 DONE: Saved to Frequency_Features_Only.csv | Total rows: %d\n", height(feature_table));
