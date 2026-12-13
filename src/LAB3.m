%%
%System
A = [0 4.5; 0 -2.13];
B = [0; 0.57];
C = [1 0];
D = 0;

K=[6.5 7];%velocity gain up
Ki = 7;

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
eData = [];
timeData = [];

%%
uData = [];
zData = [];

%%
%   The input setpoint is in Volts and can vary from 0 to 10 Volts because the position pot is refered to GND
% Set the desired position
y_r = 9;

% Set initial time to zero
t=0;
z=0;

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


	e = theta - y_r;
	%η κατάσταση που προσθέσαμε
    z = z + e *(toc - t);

    %ο ελεγκτής
    u = -K*[theta; vtacho] - Ki*z;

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
	eData = [eData e];
    uData = [uData u];
    zData = [zData z];
end

% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

% Information not needed
% writePWMVoltage(a, 'D6', 0)
% writePWMVoltage(a, 'D9', 0)

disp(['End of control Loop. Press enter to see diagramms']);
pause();

%%
figure(1)
plot(timeData, positionData);
xlabel('Χρόνος [s]')
ylabel('Θ x_1 [V]')
title('position')

figure(2)
plot(timeData, velocityData);
xlabel('Χρόνος [s]')
ylabel('Tαχύτητα [V]')
title('velocity')

figure(3)
plot(timeData, uData);
xlabel('Χρόνος [s]')
ylabel('Σήμα ελέγχου [V]')
title('control signal')

figure(4)
plot(timeData, positionData);
yline(y_r);
xlabel('Χρόνος [s]')
title('theta-y_r')

figure(5)
plot(timeData, zData);
xlabel('Χρόνος [s]')
title('integration')