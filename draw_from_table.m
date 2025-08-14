function [age_out] = draw_from_table(table)

      events = lower(string(table.Properties.VariableNames));
      values = table2array(table);
      probabilities = values/sum(values);

% Generate a random number between 0 and 1
randNum = rand;

% Calculate cumulative probabilities
cumulativeProbabilities = cumsum(probabilities);

% Select the event based on the random number
selectedEvent = events{find(randNum <= cumulativeProbabilities, 1)};

% Display the selected event
%disp(['Selected Event: ', selectedEvent]);
labels_out = selectedEvent; 
idx_out = find(randNum <= cumulativeProbabilities, 1);

 position_hyphen = strfind(selectedEvent, '_');       % Find position(s) of 'x'
if ~isempty(position_hyphen)
    before_hyphen = selectedEvent(2:position_hyphen(1)-1); % Everything before first 'x'
    after_hyphen = selectedEvent(position_hyphen(1)+1:end);
else
    before_hyphen = selectedEvent;            % No 'x' found, return whole string
end
youngest=str2num(before_hyphen);
oldest=str2num(after_hyphen);
if isempty(oldest), oldest=90;end
range = oldest-youngest+1;
age_out = round(youngest+range*rand, 0);
if length(age_out)<1, disp('probelm_with_age)'), end