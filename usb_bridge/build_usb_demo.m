function build_usb_demo(mode,port,baud)
% Build and validate Simulink echo demonstration, default mock (no board).
if nargin<1,mode='mock';end
if nargin<2,port='COM5';end
if nargin<3,baud=115200;end
assert(any(strcmpi(mode,{'mock','serial'})));
name=['HIL_USB_Echo_' lower(mode)];
if bdIsLoaded(name),close_system(name,0);end
new_system(name);load_system(name);closeGuard=onCleanup(@()close_system(name,0));
set_param(name,'SolverType','Fixed-step','Solver','FixedStepDiscrete','FixedStep','0.01','StopTime','1','ReturnWorkspaceOutputs','on');
add_block('simulink/Sources/Constant',[name '/Request'],'Value','[10;0;0]','SampleTime','0.01','Position',[40 75 110 110]);
add_block('simulink/User-Defined Functions/MATLAB System',[name '/USB Exchange'],'Position',[190 60 325 130]);
b=[name '/USB Exchange'];set_param(b,'System','HILUSBExchange');
try,set_param(b,'SimulateUsing','Interpreted execution');catch,end
set_param(b,'Mode',mode,'Port',port,'Baud',num2str(baud));
add_block('simulink/Sinks/Scope',[name '/View'],'Position',[410 30 460 65]);
add_block('simulink/Sinks/To Workspace',[name '/Record'],'VariableName','echo_log','SaveFormat','Structure With Time','Position',[410 115 495 150]);
add_line(name,'Request/1','USB Exchange/1','autorouting','on');add_line(name,'USB Exchange/1','View/1','autorouting','on');add_line(name,'USB Exchange/1','Record/1','autorouting','on');
if strcmpi(mode,'serial')
    % Normal-mode simulation pacing is best effort, not a real-time guarantee.
    try,set_param(name,'EnablePacing','on','PacingRate','1');catch,end
end
save_system(name,fullfile(pwd,[name '.slx']));
if strcmpi(mode,'mock')
    out=sim(name);s=out.get('echo_log');v=s.signals.values;
    if size(v,1)~=numel(s.time),v=reshape(v,3,[]).';end
    assert(all(v(:,1)==20)&&all(v(:,2)==1),'Mock echo incorrect.');
    fprintf('PASS Simulink mock echo: %d samples, all 20 and valid. Not physical.\n',numel(s.time));
end
end

