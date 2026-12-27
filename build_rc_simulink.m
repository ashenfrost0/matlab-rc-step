function modelFile = build_rc_simulink(outputDirectory)
%BUILD_RC_SIMULINK Create, simulate and save a series RC step model.
% Requires MATLAB and Simulink. Pass a writable output directory, or use pwd.
if nargin == 0
    outputDirectory = pwd;
end
model = 'astra_rc_step';
modelFile = fullfile(outputDirectory,[model '.slx']);
assert(isfolder(outputDirectory), 'Select an existing output directory.');
assert(~bdIsLoaded(model) && ~isfile(modelFile), 'Close or rename the existing model.');
new_system(model);
cleanup = onCleanup(@() close_system(model,0)); %#ok<NASGU>
add_block('simulink/Sources/Step',[model '/Input'], ...
    'Time','0','Before','0','After','5','Position',[35 70 65 100]);
add_block('simulink/Math Operations/Sum',[model '/Error'], ...
    'Inputs','+-','Position',[120 70 145 105]);
add_block('simulink/Math Operations/Gain',[model '/Inverse tau'], ...
    'Gain','10','Position',[190 73 255 102]);
add_block('simulink/Continuous/Integrator',[model '/Voltage state'], ...
    'InitialCondition','0','Position',[300 72 335 101]);
add_block('simulink/Sinks/To Workspace',[model '/Samples'], ...
    'VariableName','v_out','SaveFormat','Timeseries','Position',[400 71 490 103]);
add_line(model,'Input/1','Error/1','autorouting','on');
add_line(model,'Error/1','Inverse tau/1','autorouting','on');
add_line(model,'Inverse tau/1','Voltage state/1','autorouting','on');
add_line(model,'Voltage state/1','Samples/1','autorouting','on');
add_line(model,'Voltage state/1','Error/2','autorouting','on');
set_param(model,'StopTime','1','Solver','ode45','RelTol','1e-7', ...
    'AbsTol','1e-9','MaxStep','0.01','ReturnWorkspaceOutputs','on');
result = sim(model);
samples = result.get('v_out');
reference = 5*(1-exp(-samples.Time/0.1));
assert(max(abs(samples.Data(:)-reference(:))) < 1e-4,'Simulink RC check failed.');
save_system(model,modelFile);
end
