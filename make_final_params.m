function param = make_final_params(person_RF, p,selected_test, selected_treatment, total_cycles)
% Extract SN and SP based on selected test
%%
switch selected_test
    case 'QFTGIT'
        param.TESTSN = p.cascade_of_care.snqftgit;
        param.TESTSP = p.cascade_of_care.spqftgit;
    case 'TST10'
        param.TESTSN = p.cascade_of_care.sntst10;
        param.TESTSP = p.cascade_of_care.sptst10;
    case 'TST15'
        param.TESTSN = p.cascade_of_care.sntst15;
        param.TESTSP = p.cascade_of_care.sptst15;
    otherwise
        error('Unknown test selected.');
end

% Extract treatment-specific value

switch selected_treatment
    case '3HP'
        param.TREATCOMPLETE       = p.cascade_of_care.treat_complete_3HP;
        param.TREATEFFICACY       = p.cascade_of_care.treat_effic_3HP;
        param.TIMETOTREAT         = p.cascade_of_care.ttt3HP;
    case '4R'
        param.TREATCOMPLETE       = p.cascade_of_care.treat_complete_4R;
        param.TREATEFFICACY       = p.cascade_of_care.treat_effic_4R;
        param.TIMETOTREAT         = p.cascade_of_care.ttt4R;
    case '6H'
        param.TREATCOMPLETE       = p.cascade_of_care.treat_complete_6H;
        param.TREATEFFICACY       = p.cascade_of_care.treat_effic_6H;
        param.TIMETOTREAT         = p.cascade_of_care.ttt6H;
    case '9H'
        param.TREATCOMPLETE       = p.cascade_of_care.treat_complete_9H;
        param.TREATEFFICACY       = p.cascade_of_care.treat_effic_9H;
        param.TIMETOTREAT         = p.cascade_of_care.ttt9H;
    otherwise
        error('Unknown treatment selected.');

end
param.PART_TREAT_EFFICACY = p.cascade_of_care.partial_treatment_efficacy;

param.LEAVE_COMMMUNITY = p.cascade_of_care.emigration_rate;

param_age_at_start = person_RF{2};
param.age_at_start = param_age_at_start;
% === Extract person-level variables ===
person_index       = person_RF{1};
age                = person_RF{2};
RR_SAE             = person_RF{4};  % Risk ratio multiplier for SAE
RR_TB              = person_RF{3};  % Risk ratio multiplier for TB reactivation
hard_to_reach      = person_RF{5};  % Binary: 1 = hard to reach
hard_to_reach = hard_to_reach.value;
has_ltbi  = person_RF{6};  % "community", "contact", or ""
has_ltbi_value =has_ltbi.LTBI;

param.ATTENDCLINIC = p.cascade_of_care.att;
param.SCREEN = p.cascade_of_care.attscreen;
param.BEGINTREAT = p.cascade_of_care.begintrt;
% Modify attendance or screening if hard to reach
if hard_to_reach == 1,
    param.ATTENDCLINIC       = param.ATTENDCLINIC * p.switches.hard_to_reach_impact_clinic;     % 20% lower attendance
    param.SCREEN = param.SCREEN * p.switches.hard_to_reach_impact_screening; % 10% lower screening
end

% recent infection

effective_age = round(age);
if effective_age>85, effective_age = 85;end
param.SAE = get_sae_rate(p, selected_treatment, effective_age, RR_SAE);
param.SAEMR = get_sae_rate(p, selected_treatment, effective_age);


% Round age if necessary to match table (or use nearest logic)
% === Adjust parameters ===

if has_ltbi_value;
    age_at_infection = has_ltbi.age_at_infection;   % or however you're defining this
    years_since_infection = age-age_at_infection;
    age_max = max(p.mortality.Age);
    risk_TB_per_cycle = zeros(length(age:1:age_max), 1);
    age_per_cycle = age:1:age_max;
    time_since_infection = years_since_infection:1:(years_since_infection+length(age_per_cycle)-1);
    for cycle_number = 1:1:length(risk_TB_per_cycle)
        future_age=age+cycle_number-1;
        time_since_infection = round(age_at_infection)+cycle_number;

        if future_age>85, future_age = 85;end
        risk_active_TB_row = find(p.activeTB.age==future_age);
        if time_since_infection == 1,
            risk_activation(cycle_number) = p.activeTB.y1(risk_active_TB_row);
        elseif time_since_infection == 2,
            risk_activation(cycle_number) = p.activeTB.y2(risk_active_TB_row);
        else
            risk_activation(cycle_number) = p.activeTB.y3(risk_active_TB_row);
        end
    end
param.RR = risk_activation;
    
end

    % develop age-based parameters
    indigenous=p.switches.indigenous;
    param.MR=get_mortality_rate(p,age,indigenous );
end