function validate_buck_ramp()
% A software-only averaged plant and PI proof. Not the historical DPC test.
% Vin=24 V, L=1 mH, C=470 uF, R=12 ohm. 100 us plant, 10 ms control.
Vin=24;L=1e-3;C=470e-6;R=12;h=1e-4;Tc=0.01;
A=[0 -1/L;1/C -1/(R*C)];B=[Vin/L;0];
H=expm([A B;zeros(1,3)]*h);Ad=H(1:2,1:2);Bd=H(1:2,3);
N=20000;t=(0:N)'*h;x=zeros(N+1,2);xr=x;u=zeros(N,1);ref=12;ii=single(0);kp=single(.02);ki=single(.6);dt=single(Tc);d=0;
for k=1:N
    if mod(k-1,round(Tc/h))==0
        refNow=min(12,t(k)*60);err=single(refNow)-single(round(x(k,2)*1000))/1000;
        cand=min(single(1),max(single(-1),ii+ki*dt*err));vv=single(refNow/Vin)+kp*err+cand;
        if (vv>=0&&vv<=1)||(vv>1&&err<0)||(vv<0&&err>0),ii=cand;end
        d=double(round(min(single(1),max(single(0),single(refNow/Vin)+kp*err+ii))*1e6))/1e6;
    end
    u(k)=d;x(k+1,:)=(Ad*x(k,:).'+Bd*d).';
    % Independently integrate the same duty with RK4.
    z=xr(k,:).';f=@(q)A*q+B*d;k1=f(z);k2=f(z+h/2*k1);k3=f(z+h/2*k2);k4=f(z+h*k3);
    xr(k+1,:)=(z+h/6*(k1+2*k2+2*k3+k4)).';
end
valid=all(isfinite(x),'all')&&all(u>=0&u<=1);assert(valid);
errV=abs(x(:,2)-xr(:,2));errI=abs(x(:,1)-xr(:,1));
stats=table(max(errV),sqrt(mean(errV.^2)),max(errI),max(abs(x(end-1000:end,2)-ref)),max(x(:,2)),min(u),max(u),'VariableNames',{'MaxSolverVoltageDifference_V','RmsSolverVoltageDifference_V','MaxSolverCurrentDifference_A','Final100msMaxTrackingError_V','PeakVoltage_V','MinDuty','MaxDuty'});
writetable(stats,'buck_ramp_metrics.csv');writetable(table(t,x(:,1),x(:,2),xr(:,1),xr(:,2),[u;u(end)],'VariableNames',{'Time_s','CurrentExact_A','VoltageExact_V','CurrentRK4_A','VoltageRK4_V','Duty'}),'buck_ramp_trace.csv');
disp(stats);fprintf('PASS offline bounded duty and finite plant values. Tracking error reported, not an acceptance claim.\n');
end

