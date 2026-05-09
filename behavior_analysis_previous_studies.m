% Unified_Analysis_Complete.m
clearvars; close all; clc;

% =========================================================================
% 1. CONFIGURATION ZONE
% =========================================================================
study_name    = 'Study 1 (336 Images)'; 
results_path  = '.\Results';            
map_file_path = 'Mapa_TI.csv';          

% Stimuli Distribution
idx_aversive  = 1:112;                  
idx_neutral   = 113:336;                

% Keys
key_Rem = 37;  
key_Fam = NaN; 
key_New = 39;  
key_Omi = NaN; 

% =========================================================================
% 2. LOAD DATABASE MAPPING & INIT TRACKING
% =========================================================================
fprintf('=== RUNNING UNIFIED ANALYSIS: %s ===\n', study_name);
try
    % Forzamos a leer todo como texto para que no se pierdan letras/ceros iniciales
    opts = detectImportOptions(map_file_path);
    opts = setvartype(opts, 'char'); 
    T = readtable(map_file_path, opts);
    
    % La Columna 1 siempre será el ID, la Columna 2 será el Nombre Real
    col_IDs = string(T{:, 1});
    original_names = string(T{:, 2});
    
    % Extraer la base de datos (IAPS=1, MAD=2, etc.)
    if ismember('Categoria', T.Properties.VariableNames)
        is_DB = str2double(string(T.Categoria));
    else
        is_DB = str2double(string(T{:, 3})); 
    end
    is_DB = is_DB(:); 
catch
    error('Missing %s file or incorrect format.', map_file_path);
end

tot_items = length(is_DB);
item_seen = zeros(tot_items, 1);
item_hit  = zeros(tot_items, 1);
% =========================================================================
% 3. SUBJECTS LOOP & DATA EXTRACTION
% =========================================================================
folderList = dir(fullfile(results_path, 'S*'));
folderList = folderList([folderList.isdir]);
subjects = zeros(1, length(folderList));
for i = 1:length(folderList); subjects(i) = str2double(strrep(folderList(i).name, 'S', '')); end
N_total = length(subjects);

O_E_IAPS_R = NaN(N_total,1); O_E_IAPS_K = NaN(N_total,1); O_E_IAPS_N = NaN(N_total,1); O_E_IAPS_O = NaN(N_total,1);
O_N_IAPS_R = NaN(N_total,1); O_N_IAPS_K = NaN(N_total,1); O_N_IAPS_N = NaN(N_total,1); O_N_IAPS_O = NaN(N_total,1);
N_E_IAPS_R = NaN(N_total,1); N_E_IAPS_K = NaN(N_total,1); N_E_IAPS_N = NaN(N_total,1); N_E_IAPS_O = NaN(N_total,1);
N_N_IAPS_R = NaN(N_total,1); N_N_IAPS_K = NaN(N_total,1); N_N_IAPS_N = NaN(N_total,1); N_N_IAPS_O = NaN(N_total,1);

O_N_MAD_R = NaN(N_total,1); O_N_MAD_K = NaN(N_total,1); O_N_MAD_N = NaN(N_total,1); O_N_MAD_O = NaN(N_total,1);
N_N_MAD_R = NaN(N_total,1); N_N_MAD_K = NaN(N_total,1); N_N_MAD_N = NaN(N_total,1); N_N_MAD_O = NaN(N_total,1);

% Global counts extracted from last valid subject
cnt_OE_IAPS = 0; cnt_NE_IAPS = 0; cnt_ON_IAPS = 0; cnt_NN_IAPS = 0; cnt_ON_MAD = 0; cnt_NN_MAD = 0;

for idx = 1:N_total
    sub = subjects(idx);
    sdir = fullfile(results_path, ['S' num2str(sub)]);
    if ~isfolder(sdir); continue; end

    Old_file = fullfile(sdir, ['Oldindices_s', num2str(sub), '.mat']);
    Rec_file = fullfile(sdir, ['OutputRetr_s', num2str(sub), '.mat']);
    if ~isfile(Rec_file) || ~isfile(Old_file); continue; end

    Rec = load(Rec_file); tmp = load(Old_file);
    if ~isfield(tmp,'oldRandomAversiveIndices'); continue; end
    
    old_E = tmp.oldRandomAversiveIndices; old_N = tmp.oldRandomNeutralIndices;  
    new_E = setdiff(idx_aversive, old_E); new_N = setdiff(idx_neutral, old_N);  

    oE_IAPS = old_E(is_DB(old_E) == 1); nE_IAPS = new_E(is_DB(new_E) == 1);
    oN_IAPS = old_N(is_DB(old_N) == 1); nN_IAPS = new_N(is_DB(new_N) == 1);
    oN_MAD  = old_N(is_DB(old_N) == 2); nN_MAD  = new_N(is_DB(new_N) == 2);

    cnt_OE_IAPS = length(oE_IAPS); cnt_NE_IAPS = length(nE_IAPS);
    cnt_ON_IAPS = length(oN_IAPS); cnt_NN_IAPS = length(nN_IAPS);
    cnt_ON_MAD  = length(oN_MAD);  cnt_NN_MAD  = length(nN_MAD);

    try presented = Rec.Retr.Performance_retr(3,:); keys = Rec.Retr.Performance_retr(6,:); 
    catch try presented = Rec.r.Performance_retr(3,:); keys = Rec.r.Performance_retr(6,:);
    catch presented = Rec.Performance_retr(3,:); keys = Rec.Performance_retr(6,:); end; end
    
    all_old_for_sub = [old_E, old_N];
    for pic = all_old_for_sub
        if pic <= tot_items
            item_seen(pic) = item_seen(pic) + 1;
            idx_in_pres = find(presented == pic, 1);
            if ~isempty(idx_in_pres) && keys(idx_in_pres) == key_Rem
                item_hit(pic) = item_hit(pic) + 1;
            end
        end
    end
    
    [O_E_IAPS_R(idx), O_E_IAPS_K(idx), O_E_IAPS_N(idx), O_E_IAPS_O(idx)] = get_props(presented, keys, oE_IAPS, key_Rem, key_Fam, key_New, key_Omi);
    [O_N_IAPS_R(idx), O_N_IAPS_K(idx), O_N_IAPS_N(idx), O_N_IAPS_O(idx)] = get_props(presented, keys, oN_IAPS, key_Rem, key_Fam, key_New, key_Omi);
    [N_E_IAPS_R(idx), N_E_IAPS_K(idx), N_E_IAPS_N(idx), N_E_IAPS_O(idx)] = get_props(presented, keys, nE_IAPS, key_Rem, key_Fam, key_New, key_Omi);
    [N_N_IAPS_R(idx), N_N_IAPS_K(idx), N_N_IAPS_N(idx), N_N_IAPS_O(idx)] = get_props(presented, keys, nN_IAPS, key_Rem, key_Fam, key_New, key_Omi);
    [O_N_MAD_R(idx),  O_N_MAD_K(idx),  O_N_MAD_N(idx),  O_N_MAD_O(idx)]  = get_props(presented, keys, oN_MAD,  key_Rem, key_Fam, key_New, key_Omi);
    [N_N_MAD_R(idx),  N_N_MAD_K(idx),  N_N_MAD_N(idx),  N_N_MAD_O(idx)]  = get_props(presented, keys, nN_MAD,  key_Rem, key_Fam, key_New, key_Omi);
end

% =========================================================================
% 4. EXPORT ITEM TRACKING CSV
% =========================================================================
db_strings = strings(tot_items, 1);
db_strings(is_DB == 1) = "IAPS"; db_strings(is_DB == 2) = "Emo-MAD"; db_strings(is_DB == 3) = "WEB";

emo_strings = strings(tot_items, 1);
emo_strings(ismember(1:tot_items, idx_aversive)) = "Aversive"; 
emo_strings(ismember(1:tot_items, idx_neutral)) = "Neutral";

frac_strings = strings(tot_items, 1); 
hit_rates = zeros(tot_items, 1);
for i = 1:tot_items
    frac_strings(i) = sprintf('%d/%d', item_hit(i), item_seen(i));
    if item_seen(i) > 0; hit_rates(i) = item_hit(i) / item_seen(i); else; hit_rates(i) = NaN; end
end

% Crear la tabla final conservando el formato original de tu archivo
Item_Tracking_Table = table(col_IDs, original_names, db_strings, emo_strings, frac_strings, hit_rates, ...
    'VariableNames', {'Original_ID', 'Original_Name', 'Database', 'Emotion', 'Recall_Fraction', 'Hit_Rate'});

% writetable(Item_Tracking_Table, 'Item_Memory_Tracking.csv');
fprintf(' -> Saved Image_stats_ti336.csv\n');
writetable(Item_Tracking_Table, 'Image_stats_ti336.csv');
% =========================================================================
% 5. PLOTTING THE 6-PANEL FIGURE
% =========================================================================
figure('Color','w', 'Position', [50 50 1500 800]); 
sgtitle(sprintf('Global Behavioral Analysis: %s (N = %d)', study_name, N_total), 'FontSize', 18, 'FontWeight', 'bold');

col_R = [0 0.44 0.74]; col_K = [0.93 0.69 0.13]; col_N = [0.6 0.6 0.6]; col_O = [0.15 0.15 0.15]; 

% --- Panel 1: IAPS Old ---
subplot(2, 3, 1);
d1 = [mean(O_E_IAPS_R,'omitnan'), mean(O_E_IAPS_K,'omitnan'), mean(O_E_IAPS_N,'omitnan'), mean(O_E_IAPS_O,'omitnan');
      mean(O_N_IAPS_R,'omitnan'), mean(O_N_IAPS_K,'omitnan'), mean(O_N_IAPS_N,'omitnan'), mean(O_N_IAPS_O,'omitnan')];
b1 = bar(d1, 'stacked'); 
b1(1).FaceColor=col_R; b1(2).FaceColor=col_K; b1(3).FaceColor=col_N; b1(4).FaceColor=col_O;
set(gca, 'XTick', 1:2, 'XTickLabel', {sprintf('E (%d)', cnt_OE_IAPS), sprintf('N (%d)', cnt_ON_IAPS)}); 
ylabel('Proportion'); title('IAPS - OLD Items'); ylim([0 1.1]);
add_percentages(d1);

% --- Panel 2: IAPS New ---
subplot(2, 3, 2);
d2 = [mean(N_E_IAPS_R,'omitnan'), mean(N_E_IAPS_K,'omitnan'), mean(N_E_IAPS_N,'omitnan'), mean(N_E_IAPS_O,'omitnan');
      mean(N_N_IAPS_R,'omitnan'), mean(N_N_IAPS_K,'omitnan'), mean(N_N_IAPS_N,'omitnan'), mean(N_N_IAPS_O,'omitnan')];
b2 = bar(d2, 'stacked'); 
b2(1).FaceColor=col_R; b2(2).FaceColor=col_K; b2(3).FaceColor=col_N; b2(4).FaceColor=col_O;
set(gca, 'XTick', 1:2, 'XTickLabel', {sprintf('E (%d)', cnt_NE_IAPS), sprintf('N (%d)', cnt_NN_IAPS)}); 
title('IAPS - NEW Items'); ylim([0 1.1]);
legend({'Remember', 'Familiar', 'New', 'Omission/Miss'}, 'Location', 'northeast', 'FontSize', 8);
add_percentages(d2);

% --- Panel 3: MADRID Old ---
subplot(2, 3, 4);
d3 = [0, 0, 0, 0; 
      mean(O_N_MAD_R,'omitnan'), mean(O_N_MAD_K,'omitnan'), mean(O_N_MAD_N,'omitnan'), mean(O_N_MAD_O,'omitnan')]; 
b3 = bar(d3, 'stacked'); 
b3(1).FaceColor=col_R; b3(2).FaceColor=col_K; b3(3).FaceColor=col_N; b3(4).FaceColor=col_O;
set(gca, 'XTick', 1:2, 'XTickLabel', {'E (0)', sprintf('N (%d)', cnt_ON_MAD)}); 
title('Emo-MADRID - OLD Items'); ylim([0 1.1]);
add_percentages(d3);

% --- Panel 4: MADRID New ---
subplot(2, 3, 5);
d4 = [0, 0, 0, 0; 
      mean(N_N_MAD_R,'omitnan'), mean(N_N_MAD_K,'omitnan'), mean(N_N_MAD_N,'omitnan'), mean(N_N_MAD_O,'omitnan')]; 
b4 = bar(d4, 'stacked'); 
b4(1).FaceColor=col_R; b4(2).FaceColor=col_K; b4(3).FaceColor=col_N; b4(4).FaceColor=col_O;
set(gca, 'XTick', 1:2, 'XTickLabel', {'E (0)', sprintf('N (%d)', cnt_NN_MAD)}); 
ylabel('Proportion'); title('Emo-MADRID - NEW Items'); ylim([0 1.1]);
add_percentages(d4);

% --- Panel 5: SDT Strict vs Lax ---
subplot(2, 3, 3);
x_hits = [1, 2.5, 4]; x_fas = [1.3, 2.8, 4.3];
Y_hits = [mean(O_E_IAPS_R,'omitnan'), mean(O_E_IAPS_K,'omitnan'); 
          mean(O_N_IAPS_R,'omitnan'), mean(O_N_IAPS_K,'omitnan'); 
          mean(O_N_MAD_R,'omitnan'),  mean(O_N_MAD_K,'omitnan')];
Y_fas  = [mean(N_E_IAPS_R,'omitnan'), mean(N_E_IAPS_K,'omitnan'); 
          mean(N_N_IAPS_R,'omitnan'), mean(N_N_IAPS_K,'omitnan'); 
          mean(N_N_MAD_R,'omitnan'),  mean(N_N_MAD_K,'omitnan')];

bh = bar(x_hits, Y_hits, 0.25, 'stacked'); hold on;
bh(1).FaceColor = [0.2 0.6 0.5]; bh(2).FaceColor = [0.6 0.8 0.7]; 
bf = bar(x_fas, Y_fas, 0.25, 'stacked'); 
bf(1).FaceColor = [0.8 0.3 0.3]; bf(2).FaceColor = [0.9 0.6 0.6]; 

% ETIQUETAS LIMPIAS AQUÍ
set(gca, 'XTick', [1.15, 2.65, 4.15], 'XTickLabel', {'IAPS E', 'IAPS N', 'MAD N'});
title('Metrics'); ylim([0 1.1]); ylabel('Proportion');
legend([bh(1), bh(2), bf(1), bf(2)], {'Hit (R)', 'Hit (+K)', 'FA (R)', 'FA (+K)'}, 'Location', 'northwest', 'FontSize', 8);

% --- Panel 6: Neutral True Memory (Pr Strict) ---
subplot(2, 3, 6);
Pr_Neu_IAPS = O_N_IAPS_R - N_N_IAPS_R;
Pr_Neu_MAD  = O_N_MAD_R - N_N_MAD_R;
validos = ~isnan(Pr_Neu_IAPS) & ~isnan(Pr_Neu_MAD);
Pr_IAPS_clean = Pr_Neu_IAPS(validos); Pr_MAD_clean = Pr_Neu_MAD(validos);

if lillietest(Pr_IAPS_clean - Pr_MAD_clean) == 0; [~, p_val] = ttest(Pr_IAPS_clean, Pr_MAD_clean);
else; p_val = signrank(Pr_IAPS_clean, Pr_MAD_clean); end

bar([1, 2], [mean(Pr_IAPS_clean), mean(Pr_MAD_clean)], 'FaceColor', [0.49 0.18 0.56]); hold on;
errorbar([1, 2], [mean(Pr_IAPS_clean), mean(Pr_MAD_clean)], ...
         [std(Pr_IAPS_clean)/sqrt(length(Pr_IAPS_clean)), std(Pr_MAD_clean)/sqrt(length(Pr_MAD_clean))], ...
         'k.', 'LineWidth', 2);

% ETIQUETAS LIMPIAS AQUÍ
set(gca, 'XTick', 1:2, 'XTickLabel', {'IAPS N', 'MAD N'});
ylabel('Pr Index (Hits - FA)'); title(sprintf('Neutral Memory\np = %.3f', p_val)); ylim([0 max([mean(Pr_IAPS_clean), mean(Pr_MAD_clean)])*1.5]);% =========================================================================
% 6. HELPER FUNCTIONS
% =========================================================================
function [pR, pK, pN, pO] = get_props(presented, keys, target, kR, kK, kN, kO)
    valid_idx = ismember(presented, target);
    k = keys(valid_idx);
    total = max(1, length(k)); 
    pR = sum(k == kR) / total;
    if isnan(kK); pK = 0; else; pK = sum(k == kK) / total; end
    pN = sum(k == kN) / total;
    if isnan(kO); pO = sum(k ~= kR & k ~= kN & k ~= kK) / total; else; pO = sum(k == kO) / total; end
end

function add_percentages(data)
    for i = 1:size(data,1)
        y_acc = 0;
        for j = 1:size(data,2)
            val = data(i, j);
            if val > 0.04
                c = 'k'; if j==1 || j==4; c = 'w'; end
                text(i, y_acc + val/2, sprintf('%d%%', round(val*100)), 'Color', c, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
            end
            y_acc = y_acc + val;
        end
    end
end