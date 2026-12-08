%% Report figures (ICASSP / spconf two-column layout)
% Runs analysis_CRM and analysis_SPIN on all available data and exports
% vector PDFs sized for the report, into the folder 'figures'.
%
% spconf column width is about 3.39 in; all figures are made at that width
% so they can be included with \includegraphics[width=\columnwidth]{...}
% without rescaling the 8 pt fonts.

startup;

%% Measurement I (CRM)
analysis_CRM;      % clears the workspace, leaves SRT, subjects, labels, ...
close all;
cfg = report_cfg();
if ~isfolder(cfg.out_dir), mkdir(cfg.out_dir); end
names = id2label(subjects);
n_subj = numel(subjects);

% --- Figure: mean SRT +/- SD per noise type ------------------------------
[fig, ax] = new_fig(cfg, 2.3);
x = 1:n_tests;
offset = linspace(-0.27, 0.27, n_subj + 1);
h = gobjects(n_subj + 1, 1);
for s = 1:n_subj
    h(s) = errorbar(ax, x + offset(s), SRT_mean_ind(s,:), SRT_std_ind(s,:), ...
                    cfg.markers{s}, 'Color', cfg.colors(s,:), ...
                    'MarkerFaceColor', cfg.colors(s,:), 'MarkerSize', 3.5, ...
                    'LineWidth', 0.75, 'CapSize', 2.5);
end
h(end) = errorbar(ax, x + offset(end), SRT_mean_grp, SRT_std_grp, 'ks', ...
                  'MarkerFaceColor', 'k', 'MarkerSize', 4.5, ...
                  'LineWidth', 1.1, 'CapSize', 3);
set(ax, 'XTick', x, 'XTickLabel', labels, 'XTickLabelRotation', 30);
xlim(ax, [0.5 n_tests + 0.5]);
ylabel(ax, 'SRT (dB SNR)');
style_axes(ax, cfg);
add_legend(ax, h, [names, {'Group mean'}], n_subj + 1, cfg);
save_fig(fig, cfg, 'crm_srt');

% --- Figure: group-mean SRT per run (training effects) -------------------
[fig, ax] = new_fig(cfg, 2.3);
test_colors = lines(n_tests);
test_markers = {'o','s','d','^','v','>','<'};
h = gobjects(n_tests, 1);
for t = 1:n_tests
    h(t) = plot(ax, 1:n_runs, squeeze(mean(SRT(:,t,:), 1, 'omitnan')), ...
                ['-' test_markers{t}], 'Color', test_colors(t,:), ...
                'MarkerFaceColor', test_colors(t,:), 'MarkerSize', 3.5, 'LineWidth', 1);
end
h(end+1) = plot(ax, 1:n_runs, squeeze(mean(SRT, [1 2], 'omitnan')), 'k--', ...
                'LineWidth', 1.5);
set(ax, 'XTick', 1:n_runs);
xlim(ax, [0.85 n_runs + 0.15]);
xlabel(ax, 'Run'); ylabel(ax, 'SRT (dB SNR)');
style_axes(ax, cfg);
add_legend(ax, h, [labels, {'All tests'}], 3, cfg);
save_fig(fig, cfg, 'crm_runs');

% --- Figure: example adaptive tracks and the SRT averaging window --------
ex_subj = 1; ex_test = 2;   % first listener, SSN
[fig, ax] = new_fig(cfg, 1.9);
trk = tracks{ex_subj, ex_test};
yl = [floor(min(trk(:)) / 5) * 5 - 2, 2];
patch(ax, [15.5 21.5 21.5 15.5], yl([1 1 2 2]), [0.85 0.85 0.85], ...
      'EdgeColor', 'none', 'HandleVisibility', 'off');
h = gobjects(n_runs + 1, 1);
for r = 1:n_runs
    h(r) = plot(ax, 1:21, trk(:,r), '-o', 'Color', cfg.colors(r,:), ...
                'MarkerFaceColor', cfg.colors(r,:), 'MarkerSize', 2.5, 'LineWidth', 0.8);
end
h(end) = yline(ax, mean(SRT(ex_subj, ex_test, :)), 'k--', 'LineWidth', 1);
text(ax, 18.5, yl(2) - 1, 'SRT window', 'HorizontalAlignment', 'center', ...
     'VerticalAlignment', 'top', 'FontName', cfg.font, 'FontSize', cfg.fs - 1);
xlim(ax, [0.5 21.5]); ylim(ax, yl);
set(ax, 'XTick', [1 5 10 15 21]);
xlabel(ax, 'Trial'); ylabel(ax, 'SNR (dB)');
style_axes(ax, cfg);
add_legend(ax, h, [compose('Run %d', 1:n_runs), {'Mean SRT'}], n_runs + 1, cfg);
save_fig(fig, cfg, 'crm_track_example');
fprintf('Track example: %s, %s\n', names{ex_subj}, labels{ex_test});

%% Measurement II (SPIN)
analysis_SPIN;     % clears the workspace, leaves pc, pc_mean, pc_std, ...
close all;
cfg = report_cfg();
names = id2label(subjects);
n_subj = numel(subjects);

% colour each listener as in the CRM figures
crm_ids = id2label({'4AP','CC_4','s216096 - group4'});

[fig, axs] = new_fig(cfg, 2.0, 2);
ctx = {'High','Low'};
for j = 1:2
    ax = axs(j);
    vals = [reshape(pc(:,j,:), n_subj, 2)', pc_mean(j,:)'];  % context x (subjects+group)
    b = bar(ax, vals, 'BarWidth', 0.85, 'EdgeColor', 'none');
    for s = 1:n_subj
        k = find(strcmp(crm_ids, names{s}), 1);
        if isempty(k), k = s; end
        b(s).FaceColor = cfg.colors(k,:);
    end
    b(end).FaceColor = [0.25 0.25 0.25];
    errorbar(ax, b(end).XEndPoints, pc_mean(j,:), pc_std(j,:), 'k.', ...
             'LineWidth', 0.8, 'CapSize', 3, 'MarkerSize', 1);
    set(ax, 'XTick', 1:2, 'XTickLabel', ctx);
    ylim(ax, [0 118]); set(ax, 'YTick', 0:20:100);
    text(ax, 0.5, 0.97, sprintf('SNR = %d dB', snrs(j)), 'Units', 'normalized', ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
         'FontName', cfg.font, 'FontSize', cfg.fs);
    xlabel(ax, 'Context');
    if j == 1, ylabel(ax, 'Percent correct'); else, set(ax, 'YTickLabel', []); end
    style_axes(ax, cfg);
end
add_legend(ax, b, [names, {'Group mean'}], n_subj + 1, cfg);
save_fig(fig, cfg, 'spin_results');

fprintf('\nFigures written to %s\n', cfg.out_dir);

%% Local functions
function cfg = report_cfg()
cfg.out_dir = fullfile(pwd, 'figures');
cfg.width   = 3.39;               % spconf column width in inches
cfg.font    = 'Times New Roman';  % matches the spconf body font
cfg.fs      = 8;
% one colour/marker per listener, same order in every figure
cfg.colors  = [0.00 0.45 0.74; 0.85 0.33 0.10; 0.47 0.67 0.19; 0.49 0.18 0.56];
cfg.markers = {'o','d','^','v'};
end

function names = id2label(ids)
% Subject IDs from the result files -> labels used in the report
map = containers.Map({'4AP','CC_4','s216096 - group4'}, ...
                     {'s263047','s263819','s216096'});
names = ids;
for i = 1:numel(ids)
    if isKey(map, ids{i}), names{i} = map(ids{i}); end
end
end

function [fig, axs] = new_fig(cfg, height, n_axes)
% column-width figure with n_axes side-by-side axes (laid out in save_fig)
if nargin < 3, n_axes = 1; end
fig = figure('Units', 'inches', 'Position', [1 1 cfg.width height], ...
             'Color', 'w', 'Visible', 'off');
axs = gobjects(1, n_axes);
for i = 1:n_axes
    axs(i) = axes(fig, 'Units', 'normalized', ...
                  'Position', [(i-1)/n_axes + 0.1, 0.2, 0.7/n_axes, 0.6]);
    hold(axs(i), 'on'); box(axs(i), 'on'); grid(axs(i), 'on');
end
end

function style_axes(ax, cfg)
set(ax, 'FontName', cfg.font, 'FontSize', cfg.fs, 'LineWidth', 0.5, ...
        'TickDir', 'out', 'TickLength', [0.015 0.015], 'GridAlpha', 0.15);
end

function add_legend(ax, h, txt, n_cols, cfg)
lg = legend(ax, h, txt, 'NumColumns', n_cols, 'Box', 'off', ...
            'FontName', cfg.font, 'FontSize', cfg.fs);
lg.ItemTokenSize = [10 6];
end

function tight_layout(fig)
% Place the legend at the top and fit the axes tightly below it (inches).
% MATLAB's automatic layout leaves a large gap under outside legends.
drawnow;
W = fig.Position(3); H = fig.Position(4);
axs = findobj(fig, 'Type', 'axes');
[~, order] = sort(arrayfun(@(a) a.Position(1), axs));
axs = axs(order);
lg = findobj(fig, 'Type', 'legend');
top = H - 0.06;                      % room for the top y tick label
if ~isempty(lg)
    lg.Units = 'inches';
    lp = lg.Position;
    lg.Position = [(W - lp(3)) / 2, H - lp(4), lp(3), lp(4)];
    top = H - lp(4) - 0.05;
end
set(axs, 'Units', 'inches');
ti = cell2mat(arrayfun(@(a) a.TightInset, axs(:), 'UniformOutput', false));
left = ti(1,1) + 0.02; bottom = max(ti(:,2)) + 0.02; right = 0.04;
gap = 0.08;
n = numel(axs);
w = (W - left - right - gap * (n - 1) - sum(ti(2:end,1))) / n;
x = left;
for i = 1:n
    if i > 1, x = x + ti(i,1); end
    axs(i).Position = [x, bottom, w, top - bottom];
    x = x + w + gap;
end
end

function save_fig(fig, cfg, name)
tight_layout(fig);
exportgraphics(fig, fullfile(cfg.out_dir, [name '.pdf']), 'ContentType', 'vector');
exportgraphics(fig, fullfile(cfg.out_dir, [name '.png']), 'Resolution', 300);
end
