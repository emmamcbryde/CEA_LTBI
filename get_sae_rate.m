function rate = get_sae_rate(p, selected_treatment, age, RR_SAE)
  %%  % Find matching rows for the given treatment
    match_treatment = strcmp(p.sae_rate.treatment, selected_treatment);

    % Handle missing treatment rows gracefully
    if ~any(match_treatment)
        error('Treatment "%s" not found in SAE rate table.', selected_treatment);
    end

    % Cap age to the maximum age available in table
    max_age = max(p.sae_rate.Age);
    age = min(age, max_age);

    % Match age row
    match_age = (p.sae_rate.Age == age);

    % Find row that matches both
    row = find(match_treatment & match_age);

    if isempty(row)
        error('No SAE rate found for treatment "%s" at age %d.', selected_treatment, age);
    end

    % Baseline SAE rate
    base_rate = p.sae_rate.Rate(row);

    % Apply risk multiplier if provided
    if nargin < 4
        RR_SAE = ones(100, 2);  % Default multiplier
    end

    rate = base_rate * RR_SAE(age+1, 2);
    %%
end
