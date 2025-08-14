% master file
clf
clear all

% % Define allowed options
% test_options     = {'QFTGIT', 'TST10', 'TST15'};
% treatment_options = {'3HP', '4R', '6H', '9H'};
%
% % Dropdown for TEST selection
% [test_idx, tf_test] = listdlg('PromptString', 'Select TEST regimen:', ...
%     'SelectionMode', 'single', ...
%     'ListString', test_options);
%
% if ~tf_test
%     error('No test regimen selected.');
% end
%
% selected_test = test_options{test_idx};
%
% % Dropdown for TREATMENT selection
% [treat_idx, tf_treat] = listdlg('PromptString', 'Select TREATMENT regimen:', ...
%     'SelectionMode', 'single', ...
%     'ListString', treatment_options);
%
% if ~tf_treat
%     error('No treatment regimen selected.');
% end
%
% selected_treatment = treatment_options{treat_idx};

%%
%load all parameter values
parameter_values
% use the param excel file to determine the regimen used
selected_test = p.switches.test;
selected_treatment = p.switches.treatment;
%%




% run a sequence for a person
max_runs = p.switches.totalcycles;
start_year=p.switches.startyear;

% choose person
% choose parametets for this person
% params is the functions set of parameters
% get person

% person.age=60;

% param = get_param(person);
total_cycles=p.switches.totalcycles;
pop = make_population(10000, p);

%%
for person = 1:size(pop, 1);
    person
    person_RF= pop(person, :);
    param = make_final_params(person_RF, p, selected_test, selected_treatment, total_cycles );

    person_state = cell(max_runs, 1);



    has_LTBI = pop{person, 6};
    if has_LTBI.LTBI == 1,
        person_state{1} ='ltbi';
    else person_state{1}='S';
    end


    a=1;
    age_at_start = person_RF{2};
    age_this_cycle = age_at_start +  a-1;
    if contains(person_state{1}, 'ltbi')
        % for all people die or leave first
        events = {'leave', 'die', 'activeTB','survive'};
        % event_weights_this_cycle
        leave_community = param.LEAVE_COMMMUNITY;
        param_RR = param.RR( a);
        param_MR = param.MR(2, a);
        weights = [leave_community, param_MR,  param_RR, 1-leave_community-param_MR-param_RR];
        chosenEvent = datasample(events, 1, 'Weights', weights);

        if contains(chosenEvent{1}, 'leave')
            a=a+1;
            person_state{a} = 'left community';
        elseif contains(chosenEvent{1}, 'die')
            a=a+1;
            person_state{a} = 'natural death';
        elseif contains(chosenEvent{1}, 'activeTB')
            a=a+1;
            person_state{a} = 'activeTB';

        elseif contains(chosenEvent{1}, 'survive')


            p.notest = 1 - param.SCREEN;
            p.testpos = param.SCREEN * param.TESTSN;
            p.testneg = param.SCREEN * (1 - param.TESTSN);
            events = {'noTest', 'testPositive', 'testNegative'};
            weights = [p.notest, p.testpos, p.testneg];
            chosenEvent = datasample(events, 1, 'Weights', weights);

            if contains(chosenEvent{1},'noTest'),
                % Handle the case where no test is conducted
                disp('No test conducted for the person.');
                a=a+1;
                person_state{a} = 'LTBI no test';
                a=a+1;
                person_state{a} = 'LTBI_ongoing_risk';

            elseif contains(chosenEvent{1},'testPositive')
                % Handle the case where no test is conducted

                disp('test was a true positive');
                a=a+1;
                person_state{a} = 'LTBI test positive';
                events = {'no follow-up', 'follow-up'};

                p.no_clinic_att = 1 - param.ATTENDCLINIC;
                p.clinic_att = param.ATTENDCLINIC;
                weights = [p.no_clinic_att, p.clinic_att];
                chosenEvent = datasample(events, 1, 'Weights', weights);

                if contains(chosenEvent{1},'no follow-up')
                    % Handle the case where person does not return for the test
                    disp('test was a true positive, but there was no follow-up.');
                    a=a+1;
                    person_state{a} = 'LTBI_TP_no_clinical_follow_up';
                    a=a+1;
                    person_state{a} = 'LTBI_ongoing_risk';

                elseif contains(chosenEvent{1},'follow-up')
                    % Handle the case where follow-up is conducted
                    disp('test was a true positive, and there was follow-up.');

                    events = {'declined_treatment', 'started_treatment_incomplete', 'started_treatment_full', 'started_treatment_SAE'};

                    p.declined_treat = 1-param.BEGINTREAT;
                    p.partial_treat = param.BEGINTREAT*(1-param.TREATCOMPLETE-param.SAE);
                    p.sae = param.BEGINTREAT*param.TREATCOMPLETE;
                    p.complete = param.BEGINTREAT*param.SAE;
                    weights = [p.declined_treat,  p.partial_treat,p.sae, p.complete];
                    chosenEvent = datasample(events, 1, 'Weights', weights);
                    if contains(chosenEvent{1},'declined_treatment')
                        person_state{a} = 'LTBI_TP_attend_NTreat';
                        a=a+1;
                        person_state{a} = 'LTBI_ongoing_risk';
                    elseif contains(chosenEvent{1},'started_treatment_incomplete')
                        person_state{a} = 'LTBI_TP_attend_incomplete_treat';
                        events = {'incomplete_treat_success', 'incomplete_treat_fail'};

                        p.success_incomplete = param.TREATEFFICACY* param.PART_TREAT_EFFICACY;
                        p.fail_incomplete = 1-param.TREATEFFICACY* param.PART_TREAT_EFFICACY;

                        weights = [ p.success_incomplete ,   p.fail_incomplete];
                        chosenEvent = datasample(events, 1, 'Weights', weights);

                        a=a+1;
                        if contains(chosenEvent{1},'incomplete_treat_success')

                            person_state{a} = 'no_risk';
                        elseif contains(chosenEvent{1},'incomplete_treat_fail')

                            person_state{a} = 'LTBI_ongoing_risk';
                        else disp('error in incomplete treatment')
                        end

                    elseif contains(chosenEvent{1},'started_treatment_full')
                        person_state{a} = 'LTBI_TP_attend_complete_treat';
                        a=a+1;
                        events = {'complete_treat_success', 'complete_treat_fail'};
                        p.success_complete = param.TREATEFFICACY;
                        p.fail_complete = 1-param.TREATEFFICACY;

                        weights = [ p.success_complete ,   p.fail_complete];
                        chosenEvent = datasample(events, 1, 'Weights', weights);



                        a=a+1;
                        if contains(chosenEvent{1},'complete_treat_success')

                            person_state{a} = 'no_risk';
                        elseif contains(chosenEvent{1},'complete_treat_fail')

                            person_state{a} = 'LTBI_ongoing_risk';
                        else disp('error in complete treatment')
                        end

                    elseif contains(chosenEvent{1},'started_treatment_SAE')
                        person_state{a} = 'LTBI_TP_attend_SAE';
                        a=a+1;
                        events = {'death_from_sae',  'recovered_from_sae_NO_tb_risk', 'recovered_from_sae_at_tb_risk'};

                        p.death_sae = param.SAEMR;
                        p.recover_NO_risk = (1-param.SAEMR)*param.TREATEFFICACY*param.PART_TREAT_EFFICACY;
                        p.recover_TB_risk = 1-p.death_sae-p.recover_NO_risk;
                        weights = [  p.death_sae, p.recover_NO_risk, p.recover_TB_risk ];
                        chosenEvent = datasample(events, 1, 'Weights', weights);

                        if contains(chosenEvent{1},'death_from_sae')

                            person_state{a} = 'death_from_sae';

                        elseif contains(chosenEvent{1},'recovered_from_sae_NO_tb_risk')

                            person_state{a} = 'no_risk';

                        elseif contains(chosenEvent{1},'recovered_from_sae_at_tb_risk')

                            person_state{a} = 'LTBI_ongoing_risk';

                        else disp('error in SAE')
                        end

                    else disp('error no event after test positive clinic appt')
                    end
                else disp('error no event in test+')
                end
            elseif contains(chosenEvent{1},'testNegative')
                % Handle the case where no test is conducted

                disp('test was a false negative.');
                a=a+1;
                person_state{a} = 'LTBI false negative';
                a=a+1;
                events = {'no follow-up', 'follow-up'};

                p.no_clinic_att = 1 - param.ATTENDCLINIC;
                p.clinic_att = param.ATTENDCLINIC;
                weights = [p.no_clinic_att, p.clinic_att];
                chosenEvent = datasample(events, 1, 'Weights', weights);

                if contains(chosenEvent{1},'no follow-up')
                    % Handle the case where person does not return for the test
                    disp('test was a false, and there was no follow-up.');
                    a=a+1;
                    person_state{a} = 'LTBI_FN_no_clinical_follow_up';
                    a=a+1;
                    person_state{a} = 'LTBI_ongoing_risk';

                elseif contains(chosenEvent{1},'follow-up')
                    % Handle the case where follow-up is conducted
                    a=a+1;
                    person_state{a} = 'LTBI_FN_with_clinical_follow_up';
                    a=a+1;
                    person_state{a} = 'LTBI_ongoing_risk';
                else disp('problem with LTBI FN follow-up loop')
                end
            end
        else disp('error: end of death, emigrate survive without result')
        end

    elseif contains(person_state{a}, 'S')
        leave_community = param.LEAVE_COMMMUNITY;
        param_MR = param.MR(2, a);
        % no ltbi here

        events = {'leave', 'die', 'survive'};
        weights = [leave_community, param_MR, 1-leave_community-param_MR];
        chosenEvent = datasample(events, 1, 'Weights', weights);

        if contains(chosenEvent{1}, 'leave')
            a=a+1;
            person_state{a} = 'left community';
        elseif contains(chosenEvent{1}, 'die')
            a=a+1;
            person_state{a} = 'natural death';
        else

            p.notest = 1 - param.SCREEN;
            p.testpos = param.SCREEN * (1-param.TESTSP); % false positive probability
            p.testneg = param.SCREEN *param.TESTSP; % true negative probability
            events = {'noTest', 'testPositive', 'testNegative'};
            weights = [p.notest, p.testpos, p.testneg];
            chosenEvent = datasample(events, 1, 'Weights', weights);

            if contains(chosenEvent{1},'noTest'),
                % Handle the case where no test is conducted
                disp('No test conducted for the person.');
                a=a+1;
                person_state{a} = 'S_no_test';
                a=a+1;
                person_state{a} = 'no_risk';
            elseif contains(chosenEvent{1},'testNegative')

                disp('test was a true negative.');
                a=a+1;
                person_state{a} = 'S true negative';

                events = {'no follow-up', 'follow-up'};

                p.no_clinic_att = 1 - param.ATTENDCLINIC;
                p.clinic_att = param.ATTENDCLINIC;
                weights = [p.no_clinic_att, p.clinic_att];
                chosenEvent = datasample(events, 1, 'Weights', weights);

                if contains(chosenEvent{1},'no follow-up')
                    % Handle the case where person does not return for the test
                    disp('test was a true negative, and there was no follow-up.');
                    a=a+1;
                    person_state{a} = 'S_TN_no_clinical_follow_up';
                    a=a+1;
                    person_state{a} = 'no_risk';

                elseif contains(chosenEvent{1},'follow-up')
                    % Handle the case where follow-up is conducted
                    a=a+1;
                    person_state{a} = 'S_TN_with_clinical_follow_up';
                    a=a+1;
                    person_state{a} = 'no_risk';
                else disp('problem with LTBI FN follow-up loop')
                end

            elseif contains(chosenEvent{1},'testPositive')
                a=a+1;
                person_state{a} = 'S_FP';
                % Handle the case where no test is conducted
                events = {'no followup', 'followup'};

                p.no_clinic_att = 1 - param.ATTENDCLINIC;
                p.clinic_att = param.ATTENDCLINIC;
                weights = [p.no_clinic_att, p.clinic_att];
                chosenEvent2 = datasample(events, 1, 'Weights', weights);
                if contains(chosenEvent2{1},'no followup')
                    % Handle the case where no test is conducted

                    disp('test was a false positive, and there was no follow-up.');
                    a=a+1;
                    person_state{a} = 'S_FP_no_clinical_followup';
                    a=a+1;
                    person_state{a} = 'no_risk';
                elseif  contains(chosenEvent2{1},'followup')
                    % Handle the case where follow-up is conducted
                    disp('test was a false positive, and there was follow-up.');
                    a=a+1;
                    person_state{a} = 'S_FP_follow-up';
                    a=a+1;
                    events = {'declined_treatment', 'started_treatment_incomplete', 'started_treatment_full', 'started_treatment_SAE'};

                    p.declined_treat = 1-param.BEGINTREAT;
                    p.partial_treat = param.BEGINTREAT*(1-param.TREATCOMPLETE-param.SAE);
                    p.sae = param.BEGINTREAT*param.TREATCOMPLETE;
                    p.complete = param.BEGINTREAT*param.SAE;
                    weights = [p.declined_treat,  p.partial_treat,p.sae, p.complete];
                    chosenEvent = datasample(events, 1, 'Weights', weights);



                    if contains(chosenEvent{1},'declined_treatment')
                        person_state{a} = 'S_FP_attend_NTreat';
                        a=a+1;
                        person_state{a} = 'no_risk';
                    elseif contains(chosenEvent{1},'started_treatment_incomplete')
                        person_state{a} = 'S_attend_incomplete_treat';

                        a=a+1;
                        person_state{a} = 'no_risk';

                    elseif contains(chosenEvent{1},'started_treatment_full')
                        person_state{a} = 'S_FP_attend_complete_treat';
                        a=a+1;
                        person_state{a} = 'no_risk';


                    elseif contains(chosenEvent{1},'started_treatment_SAE')
                        person_state{a} = 'S_FN_attend_SAE';
                        a=a+1;
                        events = {'death_from_sae',  'recovered_from_sae_NO_tb_risk'};

                        p.death_sae = param.SAEMR;
                        p.recover_NO_risk = (1-param.SAEMR);
                        weights = [  p.death_sae, p.recover_NO_risk ];
                        chosenEvent = datasample(events, 1, 'Weights', weights);

                        if contains(chosenEvent{1},'death_from_sae')

                            person_state{a} = 'S_death_from_sae';

                        elseif contains(chosenEvent{1},'recovered_from_sae_NO_tb_risk')

                            person_state{a} = 'no_risk';



                        else disp('error in FP SAE')
                        end
                    else disp('error in followup of FP')
                    end
                end
            end
        end
    else dis('ERROR: problem with starting state')
    end


    while a < max_runs
        age_this_cycle = age_at_start +  a-1;
        if age_this_cycle>99,
            a=a+1;
            person_state{a} = 'natural death';
            break
        elseif contains(person_state{a}, 'no_risk')
            %no further risk but can die or emigrate
            events = {'leave', 'die', 'survive'};
            leave_community = param.LEAVE_COMMMUNITY;

            param_MR = param.MR(2, a);
            weights = [leave_community, param_MR,  1-leave_community-param_MR];


            chosenEvent = datasample(events, 1, 'Weights', weights);

            if contains(chosenEvent{1}, 'leave')
                a=a+1;
                person_state{a} = 'left community';
                disp('absorbing state reached')
                break
            elseif contains(chosenEvent{1}, 'die')
                a=a+1;
                person_state{a} = 'natural death';
                disp('absorbing state reached')
                break
            elseif contains(chosenEvent{1}, 'survive')
                a=a+1;
                person_state{a} = 'no_risk';
            end
        elseif    contains(person_state{a}, 'ongoing_risk')

            events = {'leave', 'die', 'activeTB','survive'};

            weights = [leave_community, param_MR,  param_RR, 1-leave_community-param_MR-param_RR];
            chosenEvent = datasample(events, 1, 'Weights', weights);


            if contains(chosenEvent{1}, 'leave')
                a=a+1;
                person_state{a} = 'left community';
                disp('absorbing state reached')
                break
            elseif contains(chosenEvent{1}, 'die')
                a=a+1;
                person_state{a} = 'natural death';
                disp('absorbing state reached')
                break
            elseif contains(chosenEvent{1}, 'survive'),
                a=a+1;
                person_state{a} = 'ongoing_risk';
            elseif contains(chosenEvent{1}, 'activeTB')
                a=a+1;
                person_state{a} = 'activeTB';
                events = {'cure', 'die'};
                param_TBMR = p.tb_mortality.Prob(p.tb_mortality.age==age_this_cycle);
                weights = [1-param_TBMR, param_TBMR];
                chosenEvent = datasample(events, 1, 'Weights', weights);
                if contains(chosenEvent{1}, 'cure')
                    a=a+1;
                    person_state{a} = 'recoveredTB';
                elseif contains(chosenEvent{1}, 'die')
                    a=a+1;
                    person_state{a} = 'diedTB';
                    disp('absorbing state reached')
                    break


                end
            end
        elseif    contains(person_state{a}, 'recoveredTB')
            events = {'leave', 'die', 'survive'};
             param_MR = param.MR(2, a);
            weights = [param.LEAVE_COMMMUNITY, param_MR, 1-param.LEAVE_COMMMUNITY-param_MR];
            chosenEvent = datasample(events, 1, 'Weights', weights);
            a=a+1;
            if contains(chosenEvent{1}, 'leave')
                person_state{a} = 'left community';
                disp('absorbing state reached')
                break
            elseif contains(chosenEvent{1}, 'die')
                person_state{a} = 'natural death';
                disp('absorbing state reached')
                break
            elseif contains(chosenEvent{1}, 'survive')
                person_state{a} = 'recoveredTB';
            end
        elseif contains(person_state{a}, 'activeTB')
            events = {'cure', 'die'};
            param_TBMR = p.tb_mortality.Prob(p.tb_mortality.age==age_this_cycle);
            weights = [1-param_TBMR, param_TBMR];
            chosenEvent = datasample(events, 1, 'Weights', weights);
            if contains(chosenEvent{1}, 'cure')
                a=a+1;
                person_state{a} = 'recoveredTB';
            elseif contains(chosenEvent{1}, 'die')
                a=a+1;
                person_state{a} = 'diedTB';
                disp('absorbing state reached')
                break
            end

        elseif    contains(person_state{a}, 'natural death')||contains(person_state{a}, 'left community')

            disp('absorbing state reached')
            break
        end
    end

    
    %here we process what happens to each person
    person_state_total{person} = person_state;
end
%%
% Extract unique states across all persons and save to parameters.xlsx -> 'states'
[unique_states, state_counts] = save_unique_states(person_state_total, 'parameters.xlsx', 'states');

% (Optional) quick console summary
disp(table(unique_states, state_counts, 'VariableNames', {'state','count'}));


