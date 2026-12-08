%% Measurement II: Influence of sentence context - data analysis
% Imports all SPIN results, compares every response with the final word of
% the presented sentence (SPIN_key, transcribed from SPIN_lists.pdf), counts
% the correct responses for high-context (H) and low-context (L) sentences
% at each SNR, converts them to percent correct, and plots the results for
% every group member and for the group average.
%
% Each result file <SubjectID>.mat contains
%   res   : 50-by-2 cell array, column j = responses to list j ('word, H')
%   lists : the two sentence lists used
%   snrs  : the SNR of each list (5 and 0 dB)

clear; close all; clc;

% SPIN files should be in Results_SPIN, but also look in Results_CRM in
% case they were saved there
search_dirs = {'Results_SPIN', 'Results_CRM'};

%% Find all SPIN result files (any .mat containing 'res' and 'lists')
files = {};
subjects = {};
for d = 1:numel(search_dirs)
    f = dir(fullfile(search_dirs{d}, '*.mat'));
    for i = 1:numel(f)
        fname = fullfile(f(i).folder, f(i).name);
        vars = whos('-file', fname);
        if all(ismember({'res','lists'}, {vars.name}))
            files{end+1}    = fname;            %#ok<SAGROW>
            subjects{end+1} = f(i).name(1:end-4); %#ok<SAGROW>
        end
    end
end
n_subj = numel(subjects);
if n_subj == 0
    error('No SPIN result files found in %s', strjoin(search_dirs, ', '));
end

[key_words, key_context] = SPIN_key();
ctx_names = {'H','L'};

% Responses are scored by exact (case-insensitive) match with the final
% word. Misspellings you decide to count as correct can be accepted by hand
% here as {subject, list, sentence}; the misses printed below help find them.
accept = {
    % 'CC_4', 4, 16      % e.g. "cruis" for "cruise"
};

%% Score responses
% pc(subject, snr, context) in percent; context 1 = H, 2 = L
pc = nan(n_subj, 2, 2);
for s = 1:n_subj
    data = load(files{s}, 'res', 'lists', 'snrs');
    if isfield(data, 'snrs'), snrs = data.snrs; else, snrs = [5 0]; end
    fprintf('\n%s (lists %d and %d)\n', subjects{s}, data.lists);
    for j = 1:2
        list = data.lists(j);
        % response word = text before the comma, lower case
        resp = lower(strtrim(extractBefore(string(data.res(:,j)), ',')));
        correct = resp == string(key_words(:,list));
        for a = 1:size(accept, 1)
            if strcmp(accept{a,1}, subjects{s}) && accept{a,2} == list
                correct(accept{a,3}) = true;
            end
        end
        for c = 1:2
            idx = key_context(:,list) == ctx_names{c};
            pc(s,j,c) = 100 * sum(correct(idx)) / sum(idx);
            fprintf('  SNR %2d dB, %s: %2d/%d correct (%5.1f%%)\n', snrs(j), ...
                    ctx_names{c}, sum(correct(idx)), sum(idx), pc(s,j,c));
        end
        % list misses that are not '?', to check for spelling variants
        miss = find(~correct & resp ~= "?");
        for m = miss'
            fprintf('    #%02d answered "%s", correct "%s" (%s)\n', m, resp(m), ...
                    key_words{m,list}, key_context(m,list));
        end
    end
end

%% Group statistics (mean and SD across group members)
pc_mean = squeeze(mean(pc, 1));   % snr x context
pc_std  = squeeze(std(pc, 0, 1));

fprintf('\nGroup mean (n = %d), percent correct +/- SD\n', n_subj);
for j = 1:2
    fprintf('  SNR %2d dB: H %5.1f +/- %4.1f,  L %5.1f +/- %4.1f\n', snrs(j), ...
            pc_mean(j,1), pc_std(j,1), pc_mean(j,2), pc_std(j,2));
end

%% Figure: percent correct per SNR and context, individuals and group
figure('Name','SPIN results','Color','w');
tl = tiledlayout('flow', 'TileSpacing', 'compact');
snr_labels = arrayfun(@(x) sprintf('%d dB', x), snrs, 'UniformOutput', false);
for s = 1:n_subj + 1
    nexttile; hold on; box on; grid on;
    if s <= n_subj
        b = bar(squeeze(pc(s,:,:)));
        err = zeros(2);
        title(subjects{s}, 'Interpreter', 'none');
    else
        b = bar(pc_mean);
        err = pc_std;
        % error bars at the centre of each bar
        for c = 1:2
            errorbar(b(c).XEndPoints, pc_mean(:,c), pc_std(:,c), 'k.', 'LineWidth', 1);
        end
        title(sprintf('Group mean \\pm SD (n = %d)', n_subj));
    end
    % value labels above the bar (or above the error bar)
    for c = 1:2
        text(b(c).XEndPoints, b(c).YEndPoints + err(:,c)' + 3, ...
             compose('%.0f', b(c).YEndPoints), ...
             'HorizontalAlignment', 'center', 'FontSize', 9);
    end
    set(gca, 'XTick', 1:2, 'XTickLabel', snr_labels, 'FontSize', 11);
    ylim([0 110]);
    xlabel('SNR'); ylabel('Percent correct');
end
lg = legend(b, {'High context','Low context'});
lg.Layout.Tile = 'east';
title(tl, 'Measurement II: final-word intelligibility in SSN');
