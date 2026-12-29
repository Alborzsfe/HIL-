function build_buck_usb(mode,port,baud)
% Two rate software demonstration. In serial mode the board closes loop;
% normal-mode pacing is best effort. No physical target has been tested.
if nargin<1,mode='mock';end
if nargin<2,port='COM5';end
if nargin<3,baud=115200;end
assert(any(strcmpi(mode,{'mock','serial'})));
name=['HIL_Buck_PI_' lower(mode)];h=1e-4;Tc=.01;L=1e-3;C=470e-6;R=12;Vin=24;
A=[0 -1/L;1/C -1/(R*C)];B=[Vin/L;0];H=expm([A B;zeros(1,3)]*h);Ad=H(1:2,1:2);Bd=H(1:2,3);
if bdIsLoaded(name),close_system(name,0);end
new_system(name);load_system(name);guard=onCleanup(@()close_system(name,0));
set_param(name,'SolverType','Fixed-step','Solver','FixedStepDiscrete','FixedStep','1e-4','StopTime','2','ReturnWorkspaceOutputs','on');
add_block('simulink/Discrete/Discrete State-Space',[name '/Buck Plant'],'A',mat2str(Ad,17),'B',mat2str(Bd,17),'C','eye(2)','D','zeros(2,1)','InitialCondition','[0;0]','SampleTime','1e-4','Position',[510 100 635 175]);
add_block('simulink/Signal Routing/Demux',[name '/Plant currents voltage'],'Outputs','2','Position',[670 90 675 180]);
add_block('simulink/Sources/Digital Clock',[name '/Clock'],'SampleTime','1e-4','Position',[40 228 80 255]);
add_block('simulink/Math Operations/Gain',[name '/Ramp slope'],'Gain','60','Position',[100 228 135 258]);
add_block('simulink/Discontinuities/Saturation',[name '/Reference'],'UpperLimit','12','LowerLimit','0','Position',[160 228 205 258]);
add_block('simulink/Signal Routing/Mux',[name '/Telemetry vector'],'Inputs','3','Position',[145 100 150 190]);
add_block('simulink/Discrete/Zero-Order Hold',[name '/Sample 10 ms'],'SampleTime','0.01','Position',[180 120 230 170]);
add_block('simulink/User-Defined Functions/MATLAB System',[name '/Controller PI'],'Position',[270 100 395 180]);
b=[name '/Controller PI'];set_param(b,'System','HILUSBPI');
try,set_param(b,'SimulateUsing','Interpreted execution');catch,end
set_param(b,'Mode',mode,'Port',port,'Baud',num2str(baud));
add_block('simulink/Signal Routing/Demux',[name '/Control results'],'Outputs','3','Position',[430 95 435 180]);
add_block('simulink/Sinks/To Workspace',[name '/PlantLog'],'VariableName','plant_log','SaveFormat','Structure With Time','Position',[715 35 810 75]);
add_block('simulink/Sinks/To Workspace',[name '/ControlLog'],'VariableName','control_log','SaveFormat','Structure With Time','Position',[455 240 560 275]);
add_block('simulink/Sinks/Scope',[name '/Vout'],'Position',[725 125 775 170]);
wires={'Clock/1','Ramp slope/1';'Ramp slope/1','Reference/1';'Telemetry vector/1','Sample 10 ms/1';'Sample 10 ms/1','Controller PI/1';'Controller PI/1','Control results/1';'Controller PI/1','ControlLog/1';'Control results/1','Buck Plant/1';'Buck Plant/1','Plant currents voltage/1';'Buck Plant/1','PlantLog/1';'Plant currents voltage/2','Telemetry vector/1';'Plant currents voltage/1','Telemetry vector/2';'Reference/1','Telemetry vector/3';'Plant currents voltage/2','Vout/1'};
for k=1:size(wires,1),add_line(name,wires{k,1},wires{k,2},'autorouting','on');end
if strcmpi(mode,'serial'),try,set_param(name,'EnablePacing','on','PacingRate','1');catch,end,end
save_system(name,fullfile(pwd,[name '.slx']));
if strcmpi(mode,'mock')
  out=sim(name);p=out.get('plant_log');c=out.get('control_log');
  v=logMatrix(p,2);q=logMatrix(c,3);
  assert(size(v,2)==2&&size(q,2)==3&&all(isfinite(v),'all')&&all(q(:,1)>=0&q(:,1)<=1)&&all(q(:,2)==1),'Mock loop validation failed.');
  T=table(numel(p.time),numel(c.time),max(v(:,2)),max(abs(v(p.time>=1.9,2)-12)),min(q(:,1)),max(q(:,1)),'VariableNames',{'PlantSamples','ControlSamples','Peak_V','Last100msMaxError_V','MinDuty','MaxDuty'});
  disp(T);writetable(T,'buck_simulink_metrics.csv');
  writetable(table(p.time,v(:,1),v(:,2),'VariableNames',{'Time_s','Current_A','Voltage_V'}),'buck_simulink_trace.csv');
  writetable(table(c.time,q(:,1),q(:,2),'VariableNames',{'Time_s','Duty','Valid'}),'buck_simulink_control.csv');
  fprintf('PASS Simulink software-only closed loop: fixed 100 us plant, 10 ms PI.\n');
end
end

function v=logMatrix(s,width)
v=s.signals.values;n=numel(s.time);assert(numel(v)==n*width);if size(v,1)==n,v=reshape(v,n,width);elseif size(v,ndims(v))==n,v=reshape(v,width,n).';else,error('Unexpected log shape');end
end

