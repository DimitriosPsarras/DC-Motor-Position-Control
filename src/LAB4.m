%System state-space
A = [0 4.5; 0 -2.13];
B = [0; 0.57];
C = [1 0];
D = 0;

%Διάνυσμα πόλων παρατηρητή
p_observer = [-12 -13];
%Πίνακας L για τοποθέτηση πόλων
L = (place(A', C', p_observer))';

%Αρχική εκτίμηση 
x_hat = [6; 0];

%Διάνυσμα πόλων ελεγκτή
p_controller = [-10; -10.1];
K = place(A, B, p_controller);
kr = -1/(C*inv(A-B*K)*B);

%%
% This must be calculated according to lab information
V_7805 = 5.3367;
Vref_arduino = 4.8793;

%% Code to clear arduino variable if necessary
% clear
% delete(instrfind({'Port'}, {'COM7'}));
% a = arduino;
%a = arduino('COM3');

%%
% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

% Information not needed
% writePWMVoltage(a, 'D6', 0)
% writePWMVoltage(a, 'D9', 0)

% Initialize matrix to fill with information
positionData = [];
velocityData = [];
uData = [];
timeData = [];

%%
%observer
position_hatData = [];
velocity_hatData = [];

%%
%   The input setpoint is in Volts and can vary from 0 to 10 Volts because the position pot is refered to GND
% Set the desired position
y_r = 9;

% Set initial time to zero
t=0;

% CLOSE ALL PREVIOUS FIGURES FROM SCREEN
close all

% WAIT A KEY TO PROCEED
disp(['Connect cable from Arduino to Input Power Amplifier and then press enter to start controller']);
pause()

% START CLOCK
tic
 
while(t<5)  
    
	velocity = analogRead(a, 3);
	position = analogRead(a, 5);

	theta = 3 * Vref_arduino * position / 1023;

	vtacho = 2 * (2 * velocity * Vref_arduino / 1023 - V_7805);

	% Information not needed
	% position = readVoltage(a, 'A5');
	% velocity = readVoltage(a, 'A3'); 
	% theta = 3 * Vref_arduino * position / 5;
	% vtacho = 2 * (2 * velocity * Vref_arduino / 5 - V_7805);

    %Είσοδος για ερώτημα 1
	%u = 7;
    
    %Είσοδος για ερώτημα 2
    u = -K*x_hat + kr*y_r;
    %saturation
    if abs(u) > 10
		u = sign(u) * 10;
    end

    %Αλγόριθμος εκτίμησης κατστάσεων μέσα στο loop
    x_hat_dot = A*x_hat + B*u + L*(C*[theta; vtacho] - C*x_hat);
    x_hat = x_hat + x_hat_dot*(toc-t);
    %Εκτίμηση της κάθε κατάστασης
    theta_hat = x_hat(1,:);
    vtacho_hat = x_hat(2,:);
	
	
    
	if u > 0
		analogWrite(a, 6, 0);
		analogWrite(a, 9, min(round(u / 2 * 255 / Vref_arduino), 255));
		
	%	writePWMVoltage(a, 'D6', 0)
	%	writePWMVoltage(a, 'D9', abs(e) / 2)
	else
		analogWrite(a, 9, 0);
		analogWrite(a, 6, min(round(-u / 2 * 255 / Vref_arduino), 255));
	
	%    writePWMVoltage(a, 'D9', 0)
	%	writePWMVoltage(a, 'D6', abs(e) / 2)
    end

    


	% Set time to current time
	t = toc;

	% Update matrices with information    
	timeData = [timeData t];
	positionData = [positionData theta];
	velocityData = [velocityData vtacho];
	uData = [uData u];
    %%
    position_hatData = [position_hatData theta_hat];
    velocity_hatData = [velocity_hatData vtacho_hat];

end

% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

% Information not needed
% writePWMVoltage(a, 'D6', 0)
% writePWMVoltage(a, 'D9', 0)
close all;
%%
%Διαγράμματα
figure(1)
plot(timeData, position_hatData);
hold on;
plot(timeData, positionData);
title('Position - PositionHat')
hold off;

figure(2)
plot(timeData, velocity_hatData);
hold on;
plot(timeData, velocityData);
title('Velocity - VelocityHat')
hold off;

figure(3)
plot(timeData, positionData);
title('Position')
hold off;

figure(4)
plot(timeData, velocityData);
title('Velocity')
hold off;

figure(5)
plot(timeData, uData);
title('Control Signal')
hold off;

figure(6)
plot(timeData, positionData);
yline(y_r);
title('Theta-y_r')

