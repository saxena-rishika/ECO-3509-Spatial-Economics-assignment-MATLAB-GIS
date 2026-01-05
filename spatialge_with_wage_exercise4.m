clc; clear;

%% Declare globals (must match solveGE.m)
global sigma alpha beta N tau ubar Abar Lbar

%% PARAMETERS
sigma = 3.5;
alpha = 0.055;
beta  = 0.07;

validparam = 1 + beta*sigma - alpha*(sigma-1);
disp(['validparam = ', num2str(validparam)]);

N    = 3;
tau  = 2*ones(N,N) - eye(N);
ubar = ones(N,1);
Abar = ones(N,1);
Lbar = 12;

%% SOLVE the GE model
% --------- EXERCISE 4: alpha = 0.055, repeat 1-3 ---------
scenarioNames = {'alpha055_baseline'; ...
                 'alpha055_tau50'; ...
                 'alpha055_LbarHigh'; ...
                 'alpha055_AbarHigh'};

results = [];   % we will stack tables

for s = 1:4
    % Reset baseline parameters for each run
    sigma = 3.5;
    beta  = 0.07;
    N     = 3;
    ubar  = ones(N,1);
    Abar  = ones(N,1);
    Lbar  = 12;
    tau   = 2*ones(N,N) - eye(N);  % default 100% trade cost

    alpha = 0.055;   % agglomeration fixed for all scenarios in Exercise 4

    % Apply the scenario-specific change
    if s == 2
        % Trade cost 50%
        tau  = 1.5*ones(N,N) - 0.5*eye(N);
    elseif s == 3
        % Higher Lbar
        Lbar = 24;   % or whatever you chose in Exercise 2
    elseif s == 4
        % Higher Abar
        Abar = 1.1*ones(N,1);
    end

    % Solve GE
    obj = @(x) solveGE(x);
    X0  = ones(2*N+1,1);
    options = optimoptions('fsolve','Display','off');
    model_output = fsolve(obj, X0, options);

    P     = model_output(1:N);
    L     = model_output(N+1:2*N);
    W_bar = model_output(2*N+1);

    w = W_bar .* (L.^beta) .* P ./ ubar;
    Wvec = W_bar * ones(N,1);

    scenarioCol = repmat(scenarioNames(s), N, 1);
    T = table(scenarioCol, (1:N)', P, L, w, Wvec, ...
        'VariableNames', {'Scenario','Region','Price_P','Labor_L','Wage_w','Welfare_Wbar'});

    results = [results; T];  %#ok<AGROW>
end

disp(results);
writetable(results,'exercise4_results_alpha055.xlsx');
