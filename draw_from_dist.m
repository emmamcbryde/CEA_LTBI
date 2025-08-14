 function [labels_out, idx_out] = draw_from_dist(dist)
% dist: table or struct with fields/vars: label, prob   (names flexible)
% n:    number of draws (default 1)
%
% Returns:
%   labels_out: cellstr of chosen labels (or [] if no labels)
%   idx_out:    indices into the input rows

 

    % ----- extract labels & probs no matter the field names -----
        % try common names
        varnames = lower(string(dist.Properties.VariableNames));
        lab_col = find(ismember(varnames, ["label","labels","name","category","agegroup","value"]), 1);
        pr_col  = find(ismember(varnames, ["prob","proportion","p","weight","weights"]), 1);
        if isempty(lab_col) || isempty(pr_col)
            error('draw_from_dist: Could not find label/prob columns in table.');
        end
        labels = dist{:, lab_col};
        probs  = dist{:, pr_col};
 

    % coerce labels to cellstr for output
    if isstring(labels), labels = cellstr(labels); end
    if isnumeric(labels), labels = cellstr(string(labels)); end

    % ----- validate probs -----
    probs = probs(:);
    if any(~isfinite(probs)) || any(probs < 0)
        error('draw_from_dist: probabilities must be finite and non-negative.');
    end
    if sum(probs) == 0
        error('draw_from_dist: probabilities sum to zero.');
    end
    probs = probs / sum(probs);  % normalize

    % ----- sample -----
    edges = [0; cumsum(probs)];
    edges(end) = 1;                % safety against fp error
    u = rand(n,1);
    idx_out = discretize(u, edges); % 1..K indices
    if isempty(labels)
        labels_out = [];
    else
        labels_out = labels(idx_out);
    end
 end
