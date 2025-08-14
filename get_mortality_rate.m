function mr = get_mortality_rate(p, age, indigenous)
% GET_MORTALITY_RATE - Look up mortality rate from parameter structure
% Inputs:
%   p             - parameter structure with .mortality table
%   age           - age in years (integer)
%   year          - calendar year (e.g., 2020)
%   mrate_label   - 'High', 'Med', 'Low', etc. (optional, default = 'High')
% Output:
%   mr            - mortality rate (Prob) from table



    % Clamp age to max in table
    max_age = max(p.mortality.Age);
    age_span = age:1:max_age;
    % Ensure age is within the valid range
    if age < min(p.mortality.Age) || age > max_age
        error('Age %d is out of bounds. Valid range is [%d, %d].', ...
              age, min(p.mortality.Age), max_age);
    end
for a=1:length(age_span)
    % Filter rows
    age_consider = age_span(a) ;
    row_age = p.mortality.Age == age_consider;
    mortality_rate(a) = p.mortality.Prob(row_age);
end


    mr = mortality_rate;
    if indigenous
        mr = mr * 1.7; % Adjust for indigenous status
    end

  mr=[age_span;mr];
end
