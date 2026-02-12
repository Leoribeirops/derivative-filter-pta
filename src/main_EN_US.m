%% 0) Clear everything
% -----------------------
clc; clear;

%% 1) Paths
% Get computer name
hostname = getenv('COMPUTERNAME');   % Windows
hostname = strtrim(hostname);

project_location = pwd;

cd('data');
load('HPF_out.mat');
x = HPF_out; % ECG INPUT
cd('../');

fs = 360; %
n  = (0:length(x)-1); % sample index axis

figure('Name', 'LPF OUT');
plotN = 120;
plot( ...
    n(1:plotN), x(1:plotN), ...
    'Color', 'r', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-' , ...
    'DisplayName', 'ECG (MIT-BIH)' ...
    );
grid on; grid minor;
title('ECG'); xlabel('Samples'); ylabel('Amplitude');
legend('Location','northeast');

% Cosim_setup
load = ones(1, length(x));
N = 650e3;
reset = zeros(1, N);
reset(1) = 1;
load = ones(1, N);
load(1) = 0;

disp('Project Ready');

%% Stimulus Generator: IMPULSE (check coefficients)
fs = 360; %
n  = (0:length(x)-1); % sample index axis

% Configuration
N_total = 120;      % 100 samples are enough to flush the pipeline
amplitude = 1;      % High value, but within 13 bits (Max 4095)

% Create a zero vector
% ecg_impulse = zeros(N_total, 1);
ecg_impulse = zeros(1, N_total);

% Inject the impulse at sample 10 (gives time for reset to pass)
ecg_impulse(10) = amplitude;

% Inject the impulse at sample 10 (gives time for reset to pass)
% ecg_impulse(23) = amplitude;

x = ecg_impulse;

% Force 'x' to be a ROW vector (1xN), regardless of input shape
x = x(:)';

disp('>>> Stimulus Generator: IMPULSE (check coefficients) DONE <<<');

figure('Name', 'Impulse');
plotN = 20;
plot( ...
    n(1:plotN), x(1:plotN), ...
    'Color', 'r', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-' , ...
    'DisplayName', 'Impulse' ...
    );
grid on; grid minor;
title('Impulse'); xlabel('Samples'); ylabel('Amplitude');
legend('Location','northeast');

%% Stimulus Generator: Step (check output)
fs = 360; %
n  = (0:length(x)-1); % sample index axis

% Configuration
N_total = 120;      % 100 samples are enough to flush the pipeline
amplitude = 1;      % High value, but within 13 bits (Max 4095)

% Create a zero vector
ecg_stim = zeros(N_total, 1);

% Create the step:
% From start up to t=9 -> 0. From t=10 onward -> 1.
ecg_stim(10:end) = amplitude;

x = ecg_stim;

% Force 'x' to be a ROW vector (1xN), regardless of input shape
x = x(:)';

disp('>>> Stimulus Generator: STEP (check output) DONE <<<');

figure('Name', 'STEP');
plotN = 20;
plot( ...
    n(1:plotN), x(1:plotN), ...
    'Color', 'r', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-' , ...
    'DisplayName', 'STEP' ...
    );
grid on; grid minor;
title('STEP'); xlabel('Samples'); ylabel('Amplitude');
legend('Location','northeast');

%% How to check if it is normalized?

max_val = max(abs(x));

if max_val <= 1
    disp('The signal is normalized.');
else
    disp('The signal is NOT normalized.');
    x = x / max(abs(x));
    disp('The signal has been normalized.');
end

%%
% Pan-Tompkins derivative (5-point derivative filter)
b = (1/8) * [2 1 0 -1 -2];
a = 1;

y = filter(b, a, x);

sample_plot = 100;
disp('>>> Run the Co-Simulation <<<');

figure('Name', 'MATLAB OUTPUT');
plotN = 120;
plot( ...
    n(1:plotN), y(1:plotN), ...
    'Color', 'r', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-' , ...
    'DisplayName', 'MATLAB OUTPUT' ...
    );
grid on; grid minor;
title('MATLAB OUTPUT'); xlabel('Samples'); ylabel('Amplitude');
legend('Location','northeast');

%% Build Co-Simulation (first time)
cd('cosim_link');
cosimWizard;

% Use the HDL simulator executables at the following location
% C:\modeltech64_2020.4\win64
% Next
% Add VHDL
% Compile
% Name the HDL module to cosimulate with: Select your TOP LEVEL Arch.
% Input list: all should be inputs for better control
% Configure output data type: Usually fixed-point; signed/fraction must be considered.
% For this example, the fraction needs to be 9 bits.

%% Run tests
cd('cosim_link');
open('LPF_IMP_STEP_test.slx');

%% VHDL output
vhdl_out_DER = out.S_DER';

figure('Name', 'VHDL OUTPUT');
plotN = 120;
plot( ...
    n(1:plotN), vhdl_out_DER(1:plotN), ...
    'Color', 'b', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-' , ...
    'DisplayName', 'VHDL OUTPUT' ...
    );
grid on; grid minor;
title('VHDL OUTPUT'); xlabel('Samples'); ylabel('Amplitude');
legend('Location','northeast');

%%

figure('Name', 'Signal Comparison');

plotN = 1000;

subplot(2,1,1);
plot( ...
    n(1:plotN), y(1:plotN), ...
    'Color', 'r', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-', ...
    'DisplayName', 'MATLAB OUTPUT' ...
    );
grid on; grid minor;
title('MATLAB OUTPUT');
xlabel('Samples');
ylabel('Amplitude');
legend('Location','northeast');

subplot(2,1,2);
plot( ...
    n(1:plotN), vhdl_out_DER(1:plotN), ...
    'Color', 'b', ...
    'LineWidth', 2.5, ...
    'LineStyle', '-', ...
    'DisplayName', 'VHDL OUTPUT' ...
    );
grid on; grid minor;
title('VHDL OUTPUT');
xlabel('Samples');
ylabel('Amplitude');
legend('Location','northeast');
