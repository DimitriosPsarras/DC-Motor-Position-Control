%Εκτέλεση μία φορά πριν ξεκινήσω προαιρετικά
% delete(instrfind({'Port'}, {'COM3'}));

%Lab info
V_7805 = 5.3367;
Vref_arduino = 4.8793;

%Εκτέλεση μία φορά αυτής της εντολής στο command
% a = arduino('COM3');

%%
% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

%%
%System
A = [0 4.5; 0 -2.13];
B = [0; 0.57];
C = [1 0];
D = 0;


%Desired poles
p = [-2 -2.1];


%Feedback
K = place(A, B,p);
Acl = A - B*K;
k = -1/(C*inv(Acl)*B);
Bcl = B*k;


%%
%Επιθυμητή έξοδος
%6_9V
%Ερώτημα1_3
y_r = 9;     
%Ερώτημα 4
% ω_1 = 1.2*π
% ω_2 = 0.4*π
% ω_3 = 0.1*π
%y_r =@(t) 9 + 2*sin(0.1*pi*t);



%%
% Initialize matrix to fill with information
positionData = [];
velocityData = [];
eData = [];
timeData = [];

%%
thetaData = [];  %x1
vtachoData = [];  %x2
uData = [];       %u
%%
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

    u = -K*[theta; vtacho]+k*y_r;
    %y_r(t) για το ερώτημα 4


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

    %%
    %x1
    thetaData = [thetaData theta];
    %x2
    vtachoData = [vtachoData vtacho];
    %u
    uData = [uData u];
    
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
plot(timeData, thetaData);
xlabel('Χρόνος [s]')
ylabel('Θ x_1 [V]')
title('thita_x1')

figure(2)
plot(timeData, vtachoData);
xlabel('Χρόνος [s]')
ylabel('Ταχύτητα [V]')
title('vtacho_x2')

figure(3)
plot(timeData, uData);
xlabel('Χρόνος [s]')
ylabel('Σήμα Ελέγχου [V]')
title('control signal')

figure(4)
%Ερώτημα 1_3
plot(timeData, thetaData);
yline(y_r);   %ΜΟΝΟ για σταθερό y_r
%Ερώτημα 4
%hold on;
%plot(timeData, y_r(timeData));
%plot(timeData, arrayfun(y_r, timeData));
xlabel('Χρόνος [s]')
title('Theta-y_r')
