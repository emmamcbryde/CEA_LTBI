function rate = get_sae_mort(p, treatment, age)
    % Find matching rows for the given treatment
    match_treatment = strcmp(p.sae_mortality.treatment, treatment);

    % Handle missing treatment rows gracefully
    if ~any(match_treatment)
        error('Treatment "%s" not found in SAE rate table.', treatment);
    end

    % Cap age to the maximum age available in table
    max_age = max(p.sae_mortality.Age);
    age = min(age, max_age);

    % Match age row
    match_age = (p.sae_rate.Age == age);

    % Find row that matches both
    row = find(match_treatment & match_age);

    if isempty(row)
        error('No SAE rate found for treatment "%s" at age %d.', treatment, age);
    end

    % Baseline SAE rate
    base_rate = p.sae_rate.Rate(row);

    % Apply risk multiplier if provided
    if nargin < 4
        RR_SAE = 1;  % Default multiplier
    end

    rate = base_rate;
end
