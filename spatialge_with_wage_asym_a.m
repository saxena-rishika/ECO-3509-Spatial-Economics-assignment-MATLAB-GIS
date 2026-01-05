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
Abar(1) = 1.01;     % region 1 productivity is 1% higher than others
Lbar = 12;

%% SOLVE the GE model
obj = @(x) solveGE(x);
X0  = ones(2*N+1,1);      % initial guess
options = optimoptions('fsolve','Display','iter');
model_output = fsolve(obj, X0, options);

%% Extract P, L, W_bar
P     = model_output(1:N);
L     = model_output(N+1:2*N);
W_bar = model_output(2*N+1);

%% ***** QUESTION 2: Compute wages (IMPORTANT PART) *****

% Wage equation:
% w_i = (L_i)^beta * W_bar * P_i * ubar_i^{-1}

w = W_bar .* (L.^beta) .* P ./ ubar;
Wvec = W_bar * ones(N,1);   % same welfare for all regions
%% Display results
disp('Equilibrium with wages:')
T = table((1:N)', P, L, w, Wvec,'VariableNames', ...
          {'Region','Price_P','Labor_L','Wage_w','Welfare_Wbar'});
disp(T);

%% Save results (optional)
writetable(T,'asym_a_results.xlsx');
