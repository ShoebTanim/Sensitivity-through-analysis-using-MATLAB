% Specify the Excel file name
excelFileName = 'data.xlsx';

% Read data from the Excel file
[numData, textData, raw] = xlsread(excelFileName);

% Extract headers
headers = raw(1, :);

% Initialize variables to store changes in COD and BOD for Parameter 3
COD_changes_d3 = zeros(size(numData, 1), 4); % Columns for -20%, -10%, +10%, and +20% changes
BOD_changes_d3 = zeros(size(numData, 1), 4);

% Analyze each set of data for Parameter 3
for setIndex = 1:size(numData, 1)
    % Extract data for the current set
    set_d1 = numData(setIndex, find(strcmp(headers, 'In-Quant')));
    set_d2 = numData(setIndex, find(strcmp(headers, 'In-pH')));
    set_d3 = numData(setIndex, find(strcmp(headers, 'In-Ammonia')));
    set_d4 = numData(setIndex, find(strcmp(headers, 'In-SS')));
    set_d5 = numData(setIndex, find(strcmp(headers, 'In-Phosphate')));

    % Calculate COD and BOD values for the current set
   COD = min(min(set_d2, tanh(max((set_d2 + set_d2) - 1.50381475, 0) - set_d5.^2))) + ...
        0.5 * (atan((set_d2 - set_d4) ./ -1.0403613) + (set_d2 .* -6.18347753 - set_d1).^(1/3)) + ...
        atan((set_d3 * 3.24153995).^(1/3) .* ((set_d5.^2 + set_d3).^(1/3)))^2;

    BOD = min(min(set_d3, set_d5) - 0.4137646) .* (set_d5 - set_d3) .* min(tanh(set_d1), set_d5 .* set_d3) + ...
        ((0.5859530465 - set_d3) + set_d3) * 0.5 - (set_d1 .* set_d4) ./ ((set_d5 + 3.610348797) - (set_d3 + 1.60630814427)) + ...
        0.5 * (0.5 * (max(min(0.56964477, set_d4), set_d5) + log(7.3388037)) + set_d4 - max(set_d4, set_d3));

    % Perform sensitivity analysis for Parameter 3
    for changeIndex = 1:4 % -20%, -10%, +10%, and +20% changes
        % Adjust parameter value by the specified percentage
        switch changeIndex
            case 1 % -20%
                adjusted_d3 = set_d3 * 0.8;
            case 2 % -10%
                adjusted_d3 = set_d3 * 0.9;
            case 3 % +10%
                adjusted_d3 = set_d3 * 1.1;
            case 4 % +20%
                adjusted_d3 = set_d3 * 1.2;
        end
        
        % Calculate COD and BOD values with adjusted parameter values
        COD_adjusted = min(min(set_d2, tanh(max((set_d2 + set_d2) - 1.50381475, 0) - set_d5.^2))) + ...
        0.5 * (atan((set_d2 - set_d4) ./ -1.0403613) + (set_d2 .* -6.18347753 - set_d1).^(1/3)) + ...
        atan((adjusted_d3 * 3.24153995).^(1/3) .* ((set_d5.^2 + adjusted_d3).^(1/3)))^2;

        BOD_adjusted = min(min(adjusted_d3, set_d5) - 0.4137646) .* (set_d5 - adjusted_d3) .* min(tanh(set_d1), set_d5 .* adjusted_d3) + ...
        ((0.5859530465 - adjusted_d3) + adjusted_d3) * 0.5 - (set_d1 .* set_d4) ./ ((set_d5 + 3.610348797) - (adjusted_d3 + 1.60630814427)) + ...
        0.5 * (0.5 * (max(min(0.56964477, set_d4), set_d5) + log(7.3388037)) + set_d4 - max(set_d4, adjusted_d3));

        % Store the changes in COD and BOD for Parameter 3
        COD_changes_d3(setIndex, changeIndex) = ((COD_adjusted - COD) / COD) * 100;
        BOD_changes_d3(setIndex, changeIndex) = ((BOD_adjusted - BOD) / BOD) * 100;
    end
end

% Calculate average changes for Parameter 3
avg_COD_changes_d3 = mean(COD_changes_d3, 1);
avg_BOD_changes_d3 = mean(BOD_changes_d3, 1);

% Display the results for Parameter 3
fprintf('Impact of Parameter Changes on COD and BOD (Parameter 3 - In-Ammonia):\n');
fprintf('--------------------------------------------------------------------\n');
fprintf('   Change       |   Avg COD Change   |   Avg BOD Change\n');
fprintf('--------------------------------------------------------------------\n');
fprintf('  -20%%       |   %.4f%%      |   %.4f%%\n', avg_COD_changes_d3(1), avg_BOD_changes_d3(1));
fprintf('  -10%%       |   %.4f%%      |   %.4f%%\n', avg_COD_changes_d3(2), avg_BOD_changes_d3(2));
fprintf('  +10%%       |   %.4f%%      |   %.4f%%\n', avg_COD_changes_d3(3), avg_BOD_changes_d3(3));
fprintf('  +20%%       |   %.4f%%      |   %.4f%%\n', avg_COD_changes_d3(4), avg_BOD_changes_d3(4));
fprintf('--------------------------------------------------------------------\n');
