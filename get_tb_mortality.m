function tbmr = get_tb_mortality(p, age)
    % Round or clip the age to fit available data
    max_age = max(p.tb_mortality.age);
    lookup_age = min(round(age), max_age);  

    % Find the row matching this age
    row = p.tb_mortality(p.tb_mortality.age == lookup_age, :);

    if isempty(row)
        warning('No TB mortality rate found for age %d. Returning 0.', age);
        tbmr = 0;
    else
        tbmr = row.Prob;
    end
end
