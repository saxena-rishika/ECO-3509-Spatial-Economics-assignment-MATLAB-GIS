clc; clear;

%% Declare globals (must match solveGE.m)
global sigma alpha beta N tau ubar Abar Lbar

%% PARAMETERS
sigma = 3.5;
alpha = 0.055;
beta  = 0.075;

validparam = 1 + beta*sigma - alpha*(sigma-1);
disp(['validparam = ', num2str(validparam)]);

N    = 3;
tau  = 2*ones(N,N) - eye(N);
ubar = ones(N,1);
Abar = ones(N,1);
Lbar = 12;

%% SOLVE the GE model
% --------- EXERCISE 5: beta = 0.075, repeat 1-3 ---------
scenarioNames = {'beta075_baseline'; ...
                 'beta075_tau50'; ...
                 'beta075_LbarHigh'; ...
                 'beta075_AbarHigh'};

results = [];

for s = 1:4
    % Reset baseline parameters
    sigma = 3.5;
    alpha = 0.05;
    N     = 3;
    ubar  = ones(N,1);
    Abar  = ones(N,1);
    Lbar  = 12;
    tau   = 2*ones(N,N) - eye(N);

    beta  = 0.075;   % congestion force fixed for Exercise 5

    if s == 2
        tau  = 1.5*ones(N,N) - 0.5*eye(N);
    elseif s == 3
        Lbar = 24;
    elseif s == 4
        Abar = 1.1*ones(N,1);
    end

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

    results = [results; T];
end

disp(results);
writetable(results,'exercise5_results_beta075.xlsx');
