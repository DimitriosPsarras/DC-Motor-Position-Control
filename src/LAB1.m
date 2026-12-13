% delete(instrfind({'Port'},{'COM3'}));

x1 = 3*Vref_arduino*position/1024;
x2 = 2*(2*velocity*Vref_arduino/1024-V_7805);

