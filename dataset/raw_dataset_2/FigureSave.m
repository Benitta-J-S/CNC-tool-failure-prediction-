clear all;
clc;

% Create output directory
outputDir = 'Figure';
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

% List of specific files
fileNames = {
    "HR1_v20_1c.csv", "HR1_v40_1c.csv", "HR1_v60_1c.csv", "HR1_v80_1c.csv", "HR1_v100_1c.csv", ...
    "F22R1_v20_1c.csv", "F22R1_v40_1c.csv", "F22R1_v60_1c.csv", "F22R1_v80_1c.csv", "F22R1_v100_1c.csv", ...
    "F23R1_v20_1c.csv", "F23R1_v40_1c.csv", "F23R1_v60_1c.csv", "F23R1_v80_1c.csv", "F23R1_v100_1c.csv", ...
    "F24R1_v20_1c.csv", "F24R1_v40_1c.csv", "F24R1_v60_1c.csv", "F24R1_v80_1c.csv", "F24R1_v100_1c.csv", ...
    "F25R1_v20_1c.csv", "F25R1_v40_1c.csv", "F25R1_v60_1c.csv", "F25R1_v80_1c.csv", "F25R1_v100_1c.csv", ...
    "F12R1_v20_1c.csv", "F12R1_v40_1c.csv", "F12R1_v60_1c.csv", "F12R1_v80_1c.csv", "F12R1_v100_1c.csv"
};

% Loop over each file
for i = 1:length(fileNames)
    filename = fileNames{i};

    if exist(filename, 'file') == 2
        try
            data = readmatrix(filename);

            figure('Visible', 'off');
            plot(data);
            title(filename, 'Interpreter', 'none');
            xlabel('Sample Index');
            ylabel('Amplitude');
            grid on;

            % Clean name
            [~, nameOnly, ~] = fileparts(filename);
            cleanName = regexprep(char(nameOnly), '[^\w\d-_]', '_');

            % Construct full path as char
            fullFigPath = char(fullfile(outputDir, [cleanName, '.png']));
            disp(['Saving figure to: ', fullFigPath]);

            % Save
            saveas(gcf, fullFigPath);
            close;
        catch ME
            disp(['❌ Failed for file: ', filename]);
            disp(['Error message: ', ME.message]);
        end
    else
        disp(['⚠️ File not found: ', filename]);
    end
end

disp('✅ All plots completed.');
