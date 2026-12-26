%% Quantitative validation runner for the model
% Enables workspace logging on the existing Time Scope blocks, runs the
% model, extracts the logged signals, and writes results beside this file.

clearvars -except P; clc;

thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir)
    thisDir = pwd;
end
if ~exist('P','var')
    parameters;
end

mdl = 'fulgurguard';
load_system(fullfile(thisDir,[mdl '.slx']));

% Keep the short transient simulation window, but use the model solver
% settings already stored in the model.
set_param(mdl,'StopTime','0.05');

% The model uses Time Scope blocks.  Their variable names were stored in
% the scope configuration, but workspace logging was not enabled.  Enable it
% here so the validation script receives actual numerical data.
scopeMap = {
    'PV_Voltage_Scope',     'pv_v_log';
    'SPD2_Current_Scope',   'spd2_i_log';
    'SPD2_Voltage_Scope',   'spd2_v_log';
    'Supercap_Voltage_Scope','sc_v_log';
    'Transient_Voltage_Scope','vinv_log'
    };

for k = 1:size(scopeMap,1)
    blk = [mdl '/' scopeMap{k,1}];
    % exist_param is not a MATLAB function. Use find_system to verify the
    % block exists, then configure its Time Scope logging.
    found = find_system(mdl,'SearchDepth',1,'Name',scopeMap{k,1});
    if ~isempty(found)
        try
            cfg = get_param(found{1},'ScopeConfiguration');
            cfg.DataLogging = true;
            cfg.DataLoggingVariableName = scopeMap{k,2};
            cfg.DataLoggingSaveFormat = 'Structure With Time';
        catch ME
            error('Could not enable logging for %s: %s', scopeMap{k,1}, ME.message);
        end
    else
        warning('Scope block not found: %s', blk);
    end
end

fprintf('Running %s ...\n',mdl);
sim(mdl);

vars = scopeMap(:,2);
labels = {'PV voltage','SPD2 current','SPD2 voltage','Supercap voltage','Inverter/transient voltage'};

results = table('Size',[0 6], ...
    'VariableTypes',{'string','double','double','double','double','double'}, ...
    'VariableNames',{'Signal','Min','Max','PeakAbs','RMS','N'});

for k=1:numel(vars)
    vname = vars{k};
    if evalin('base',sprintf('exist(''%s'',''var'')',vname))
        x = evalin('base',vname);
        if isstruct(x) && isfield(x,'signals')
            y = x.signals.values;
        elseif isa(x,'timeseries')
            y = x.Data;
        else
            warning('Unsupported log format for %s.',vname);
            continue;
        end
        y = squeeze(y);
        y = y(:);
        if isempty(y)
            warning('Empty logged data for %s.',vname);
            continue;
        end
        results(end+1,:) = {labels{k},min(y),max(y),max(abs(y)),sqrt(mean(y.^2)),numel(y)}; %#ok<SAGROW>
    else
        warning('Logged variable %s was not found.',vname);
    end
end

disp(results);

csvFile = fullfile(thisDir,'validation_results.csv');
matFile = fullfile(thisDir,'validation_results.mat');
writetable(results,csvFile);
save(matFile,'results');

fprintf('\nRelay settings used by the model:\n');
fprintf('Trip threshold = %.1f V, reset threshold = %.1f V, duration = %.1f ms\n', ...
    P.Vtrip,P.Vreset,P.tTrip*1e3);
fprintf('Validation files written to:\n%s\n%s\n',csvFile,matFile);

% Keep the model open for the user to inspect the scopes.
open_system(mdl);
