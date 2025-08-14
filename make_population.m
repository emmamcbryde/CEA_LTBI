function [population_cell] =make_population (N, p)

pop=cell(N, 6);
for person =1:1:N
pop{person, 1}=person;
agegroups = struct2table(p.age_dist);
age=draw_from_table(agegroups);





% Define the events and their corresponding probabilities
pop{person, 2} = age;
comorbidities = p.comorbidities;
comorbidities.Properties.RowNames = comorbidities.Var1;
smoking_prob = table2array(comorbidities('smoking','proportion'));
smoking = smoking_prob>rand;
smoking_age = table2array(comorbidities('smoking','age_effect'));
smoking_effect = table2array(comorbidities('smoking','effect'));
alcohol_prob = table2array(comorbidities('alcohol','proportion'));
alcohol = alcohol_prob>rand;
alcohol_age = table2array(comorbidities('alcohol','age_effect'));

alcohol_effect = table2array(comorbidities('alcohol','effect'));

diabetes_prob = table2array(comorbidities('diabetes', 'proportion'));
diabetes = diabetes_prob>rand;
diabetes_age = table2array(comorbidities('diabetes','age_effect'));
diabetes_effect = table2array(comorbidities('diabetes','effect'));

lifespan = 1:1:100;
RR_TB = ones(length(lifespan), 1);
if smoking,
    RR_TB(lifespan>smoking_age) = RR_TB(lifespan>smoking_age)*smoking_effect;
end
if diabetes,
    RR_TB(lifespan>diabetes_age) = RR_TB(lifespan>diabetes_age)*diabetes_effect;
end
RR_TB = [lifespan',RR_TB];
RR_SAE = ones(length(lifespan), 1);
if alcohol,
    RR_SAE(lifespan>alcohol_age) = RR_SAE(lifespan>alcohol_age)*alcohol_effect;
end

RR_SAE = [lifespan',RR_SAE];
pop{person, 3} = RR_TB;
pop{person, 4} = RR_SAE;
% hard_to_reach

hard_to_reach_prob= p.switches.hard_to_reach_prop;
hard=hard_to_reach_prob>rand;
hard_to_reach.value = hard;
pop{person, 5} = hard_to_reach;
% pretestprob

    community_risk = p.community_risk;
community_risk.Properties.RowNames = community_risk.type;
 events = community_risk.type;
    weights = [community_risk.proportion'];
    chosenEvent = datasample(events, 1, 'Weights', weights);
LTBI_prob = table2array(community_risk(chosenEvent, 'pretest_prob'));
   LTBI = LTBI_prob>rand;
   LTBI_result.LTBI = LTBI;
   if LTBI,
LTBI_result.age_at_infection = age - round(rand*5);
   else
       LTBI_result.age_at_infection =NaN;
   end
pop{person, 6} = LTBI_result;

end

population_cell=pop;