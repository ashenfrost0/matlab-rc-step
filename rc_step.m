function [time, voltage] = rc_step()
%RC_STEP Validate the step response of an ideal series RC low-pass filter.
R = 1e3;
C = 100e-6;
inputVoltage = 5;
tau = R*C;
time = (0:0.001:1).';
model = @(~, v) (inputVoltage - v)/tau;
[~, voltage] = ode45(model, time, 0, odeset('RelTol',1e-8,'AbsTol',1e-10));
analytical = inputVoltage*(1-exp(-time/tau));
assert(max(abs(voltage-analytical)) < 1e-6, 'RC response check failed.');
plot(time, voltage, time, analytical, '--');
xlabel('Time (s)'); ylabel('Capacitor voltage (V)');
legend('ODE solution','Closed form','Location','southeast'); grid on;
end
