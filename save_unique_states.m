function [unique_states, state_counts] = save_unique_states(person_state_total, xlsxFile, sheetName)
%SAVE_UNIQUE_STATES  Extract unique state labels and write to Excel.
%   [unique_states, state_counts] = save_unique_states(person_state_total, 'parameters.xlsx', 'states')

    if nargin < 3, sheetName = 'states'; end

    allstates = strings(0,1);   % collect all text states across people

    for k = 1:numel(person_state_total)
        pst = person_state_total{k};
        if isempty(pst), continue; end

        % Identify which cells are text (char or scalar string)
        isText = cellfun(@(x) ischar(x) || (isstring(x) && isscalar(x)), pst);

        % Only take the leading run of text cells (stop at the first non-text)
        firstNon = find(~isText, 1, 'first');
        if ~isempty(firstNon)
            pst = pst(1:firstNon-1);
        end

        if isempty(pst), continue; end

        % Convert to string, trim, drop empties/missing
        s = string(pst(:));
        s = strtrim(s);
        s = s(~ismissing(s) & s ~= "");

        % Append
        allstates = [allstates; s]; %#ok<AGROW>
    end

    % Unique (preserve first-seen order) and counts
    [unique_states, ~, idx] = unique(allstates, 'stable');
    cats = categorical(idx, 1:numel(unique_states));
    state_counts = countcats(cats);

    % Write to Excel (states + counts)
    T = table(unique_states, state_counts, 'VariableNames', {'state','count'});

    % R2020a+ supports WriteMode; fall back gracefully for older versions
    try
        writetable(T, xlsxFile, 'Sheet', sheetName, 'WriteMode', 'overwritesheet');
    catch
        % Older MATLAB: delete sheet if it exists, then write
        try
            % Best-effort: write to a temp sheet name to force creation
            writetable(T, xlsxFile, 'Sheet', sheetName);
        catch ME
            warning('Failed to write sheet "%s": %s', sheetName, ME.message);
        end
    end
end
