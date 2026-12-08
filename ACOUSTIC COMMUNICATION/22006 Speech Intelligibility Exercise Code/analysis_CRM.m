%% Measurement I: Influence of different noise types - data analysis
% Imports all CRM results in Results_CRM, converts the adaptive SNR tracks
% to SRTs with calc_SRT, and plots mean SRT +/- standard deviation for the
% 7 noise types, for every group member and for the group average.
%
% Result files are named <SubjectID>_<testnumber><testname>.mat and each
% contains a 21-by-3 matrix 'snr' (one column per run).

clear; close all; clc;

results_dir = 'Results_CRM';

% test suffixes as written by CRM_GUI, and labels for plotting
tests  = {'1WN','2SSN','3AMSSN','4MTB_CRM3male','5MTB_CRM3female', ...
          '6MTB_TIMIT3male','7MTB_Spatial'};
labels = {'WN','SSN','AMSSN','MTB CRM 3M','MTB CRM 3F', ...
          'MTB TIMIT 3M','MTB spatial'};
n_tests = numel(tests);
n_runs  = 3;

%% Find all subjects (group members) from the file names
files = dir(fullfile(results_dir, ['*_' tests{1} '.mat']));
subjects = cellfun(@(f) f(1:end-numel(['_' tests{1} '.mat'])), ...
                   {files.name}, 'UniformOutput', false);
% Optionally fix the group members by hand instead, e.g.:
% subjects = {'4AP','4XY','4ZW'};
n_subj = numel(subjects);
if n_subj == 0
    error('No result files found in %s', results_dir);
end

%% Import results and compute SRTs
% SRT(subject, test, run)
SRT    = nan(n_subj, n_tests, n_runs);
tracks = cell(n_subj, n_tests);   % raw SNR tracks, kept for inspection

for s = 1:n_subj
    for t = 1:n_tests
        fname = fullfile(results_dir, [subjects{s} '_' tests{t} '.mat']);
        if ~exist(fname, 'file')
            warning('Missing file: %s', fname);
            continue
        end
        data = load(fname, 'snr');
        tracks{s,t} = data.snr;
        SRT(s,t,:)  = calc_SRT(data.snr);
    end
end

%% Statistics
% individual: mean and SD across the 3 runs of each test
SRT_mean_ind = mean(SRT, 3, 'omitnan');          % n_subj x n_tests
SRT_std_ind  = std(SRT, 0, 3, 'omitnan');

% group: mean of the individual means, SD across group members.
% With only one subject, fall back to the SD across that subject's runs.
SRT_mean_grp = mean(SRT_mean_ind, 1, 'omitnan');
if n_subj > 1
    SRT_std_grp = std(SRT_mean_ind, 0, 1, 'omitnan');
else
    SRT_std_grp = SRT_std_ind;
end

% print a table
fprintf('Mean SRT (dB SNR) +/- SD\n');
fprintf('%-14s', 'Test');
fprintf('%-16s', subjects{:}, 'Group');
fprintf('\n');
for t = 1:n_tests
    fprintf('%-14s', labels{t});
    for s = 1:n_subj
        fprintf('%6.1f +/- %-5.1f ', SRT_mean_ind(s,t), SRT_std_ind(s,t));
    end
    fprintf('%6.1f +/- %-5.1f\n', SRT_mean_grp(t), SRT_std_grp(t));
end

%% Figure 1: example adaptive tracks (first subject), to illustrate the SRT
figure('Name','Adaptive tracks','Color','w');
for t = 1:n_tests
    subplot(2,4,t); hold on; box on; grid on;
    if ~isempty(tracks{1,t})
        plot(0:20, tracks{1,t}, '-o', 'MarkerSize', 3);
        yline(mean(SRT(1,t,:), 'omitnan'), 'k--');
    end
    title(labels{t});
    xlabel('Trial'); ylabel('SNR (dB)');
    xlim([0 20]);
end
sgtitle(sprintf('SNR tracks, subject %s (dashed: mean SRT)', subjects{1}), ...
        'Interpreter', 'none');

%% Figure 2: mean SRT +/- SD for all 7 tests, individuals and group
figure('Name','SRT per noise type','Color','w'); hold on; box on; grid on;
x = 1:n_tests;
offset = linspace(-0.25, 0.25, n_subj + 1);   % spread markers per subject
h = gobjects(n_subj + 1, 1);
for s = 1:n_subj
    h(s) = errorbar(x + offset(s), SRT_mean_ind(s,:), SRT_std_ind(s,:), ...
                    'o', 'MarkerSize', 6, 'LineWidth', 1);
end
h(end) = errorbar(x + offset(end), SRT_mean_grp, SRT_std_grp, 'ks', ...
                  'MarkerSize', 9, 'MarkerFaceColor', 'k', 'LineWidth', 1.5);
set(gca, 'XTick', x, 'XTickLabel', labels, 'FontSize', 11);
xtickangle(30);
xlim([0.5 n_tests + 0.5]);
ylabel('SRT (dB SNR)');
title('Measurement I: SRT in different noise types');
legend(h, [subjects, {'Group mean'}], 'Location', 'best', 'Interpreter', 'none');

%% Figure 3: SRT per run (look for training effects)
% one axes for all tests: thick lines = group mean, thin faint lines =
% individual group members (only drawn when there is more than one)
figure('Name','Training effects','Color','w'); hold on; box on; grid on;
colors = lines(n_tests);
h = gobjects(n_tests, 1);
for t = 1:n_tests
    if n_subj > 1
        for s = 1:n_subj
            plot(1:n_runs, squeeze(SRT(s,t,:)), '-', 'Color', [colors(t,:) 0.3], ...
                 'LineWidth', 0.75, 'HandleVisibility', 'off');
        end
    end
    h(t) = plot(1:n_runs, squeeze(mean(SRT(:,t,:), 1, 'omitnan')), '-o', ...
                'Color', colors(t,:), 'MarkerFaceColor', colors(t,:), 'LineWidth', 2);
end
set(gca, 'XTick', 1:n_runs, 'FontSize', 11);
xlim([0.75 n_runs + 0.25]);
xlabel('Run'); ylabel('SRT (dB SNR)');
title('SRT per run (training effects)');
legend(h, labels, 'Location', 'eastoutside');
