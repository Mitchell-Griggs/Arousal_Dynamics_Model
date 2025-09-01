dt = 0.01; % Time increment.
T = 10; % Terminal time.
t = 0:dt:T; % Time vector.
N = length(t);

% Circadian function:
C = cos(2*pi*t);

% Parameters:
tau = 1; 
vvm = 1.2;
vmv = 2;
vvC = -10;
vvH = 1;
Av = 0;
q_wake = 1;
q_sleep = 0.8;
chi_wake = 0.017;
chi_sleep = 0.043;

% Activation functions:
Qm = @(V) 1 ./ (1 + exp(-V));
Qv = @(V) 1 ./ (1 + exp(-V));

% Initial conditions:
Vv = zeros(1,N);
Vm = zeros(1,N);
Vv(1) = 0.3;
Vm(1) = 0.7;
H = zeros(1,N);
H(1) = 0.5;

% Euler steps:
for n = 1:N-1

    % Drives:
    Dv = vvC * C(n) + vvH * H(n) + Av;
    Dm = 0.5;

    % Neural potentials:
    Vv(n+1) = Vv(n) + (vvm * Qm(Vm(n)) - Vv(n) + Dv) * dt / tau;
    Vm(n+1) = Vm(n) + (vmv * Qv(Vv(n)) - Vm(n) + Dm) * dt / tau;

    % Determine clearance/buildup values:
    if Vm(n) > Vv(n)
        % Wake:
        chi = chi_wake;
        q = q_wake;
    else
        % Sleep:
        chi = chi_sleep;
        q = q_sleep;
    end

    %chi = 1 / (1.06e5);  
    %q = 10.1e-6 * 7;     

    % Update homeostatic drive:
    H(n+1) = H(n) + (q - chi * H(n)) * dt;
end

figure(1)
plot(t, H, 'k', 'LineWidth', 2)
xlabel('Time (days)','Interpreter','latex','FontSize',16)
ylabel('Homeostatic Drive $H(t)$ is Pressure to Sleep','Interpreter','latex','FontSize',16)
legend('$H(t)$','Interpreter','latex','FontSize',16,'Location','northwest')
set(gcf,'position',[200,200,800,800])

figure(2)
hold on
plot(t, Vv, 'b', 'LineWidth', 2)
plot(t, Vm, 'r', 'LineWidth', 2)
plot(t, H, 'k', 'LineWidth', 1)
plot(t,C,'color',[0,2/3,0],'LineWidth',1)
xlabel('Time','Interpreter','latex','FontSize',16)
%ylabel('Membrane Potentials','Interpreter','latex','FontSize',16)
legend('$V_v(t)$','$V_m(t)$','$H(t)$','$C(t)$','NumColumns',2,'Interpreter','latex','FontSize',16,'Location','northwest')
axis([0,T,min([C,H,Vv,Vm])-0.5,max([C,H,Vv,Vm])+2.5])
set(gcf,'position',[200,200,800,800])

set(gca,'color','[.8,.8,.8]');
set(gcf,'color','[1,1,1]');
set(gcf, 'InvertHardcopy', 'off')
title(['$\tau=0$, $\quad V_v(10)=$ ',num2str(Vv(end)),'$\quad H(10)=$ ',num2str(H(end))],'Interpreter','latex','FontSize',16)
%set(gca, 'XTick', [], 'YTick', [])
%set(gcf,'position',[200,200,600,220])
%saveas(gcf,'Figure2A.eps','epsc')



% Delayed version with dH(t)/dt = q - chi*H(t-0.5):

figure(3)

% Initial conditions:
Vv = zeros(1,N);
Vm = zeros(1,N);
Vv(1) = 0.3;
Vm(1) = 0.7;
H = zeros(1,N);
H(1) = 0.5;

% Euler steps:
for n = 1:N-1

    Dv = vvC * C(n) + vvH * H(n) + Av;
    Dm = 0.5;

    Vv(n+1) = Vv(n) + (vvm * Qm(Vm(n)) - Vv(n) + Dv) * dt / tau;
    Vm(n+1) = Vm(n) + (vmv * Qv(Vv(n)) - Vm(n) + Dm) * dt / tau;

    if Vm(n) > Vv(n)
        chi = chi_wake;
        q = q_wake;
    else
        chi = chi_sleep;
        q = q_sleep;
    end

    %chi = 1 / (1.06e5);  
    %q = 10.1e-6 * 7;     

    if n < 101
        H(n+1) = (H(n) + (q - chi * 0.5) * dt);
        % Here is the constant H(t) = 0.5 if t < 0.
    else
        H(n+1) = H(n) + (q - chi * H(n-100)) * dt;
    end
end


hold on
plot(t, Vv, 'b', 'LineWidth', 2)
plot(t, Vm, 'r', 'LineWidth', 2)
plot(t, H, 'k', 'LineWidth', 1)
plot(t,C,'color',[0,2/3,0],'LineWidth',1)
xlabel('Time','Interpreter','latex','FontSize',16)
%ylabel('Membrane Potentials','Interpreter','latex','FontSize',16)
%legend('$V_v(t)$','$V_m(t)$','$H(t)$','$C(t)$','NumColumns',2,'Interpreter','latex','FontSize',16,'Location','northwest')
axis([0,T,min([C,H,Vv,Vm])-0.5,max([C,H,Vv,Vm])+2.5])
set(gcf,'position',[200,200,800,800])


% % % Create the textbox string dynamically
% % paramText = {
% %     ['$q_{\mathrm{wake}} = ' num2str(q_wake) '$ Waste production rate (wake)'], ...
% %     ['$q_{\mathrm{sleep}} = ' num2str(q_sleep) '$ Waste production rate (sleep)'], ...
% %     ['$\chi_{\mathrm{wake}} = ' num2str(chi_wake) '$ Clearance rate (wake)'], ...
% %     ['$\chi_{\mathrm{sleep}} = ' num2str(chi_sleep) '$ Clearance rate (sleep)'], ...
% %     ['$\tau = ' num2str(tau) '$ Time constant'], ...
% %     ['$v_{vm} = ' num2str(vvm) '$, $v_{mv} = ' num2str(vmv) '$ Coupling strengths'], ...
% %     ['$v_{vC} = ' num2str(vvC) '$, $v_{vH} = ' num2str(vvH) '$ Drive coefficients']
% % };
% 
% % Create the textbox string dynamically
% paramText = {
%     ['$q_{\mathrm{wake}} = ' num2str(q_wake) '$ Waste production rate (wake)'], ...
%     ['$q_{\mathrm{sleep}} = ' num2str(q_sleep) '$ Waste production rate (sleep)'], ...
%     ['$\chi_{\mathrm{wake}} = ' num2str(chi_wake) '$ Clearance rate (wake)'], ...
%     ['$\chi_{\mathrm{sleep}} = ' num2str(chi_sleep) '$ Clearance rate (sleep)'], ...
%     ['$v_{vm} = ' num2str(vvm) '$, $v_{mv} = ' num2str(vmv) '$ Coupling strengths'], ...
%     ['$v_{vC} = ' num2str(vvC) '$, $v_{vH} = ' num2str(vvH) '$ Drive coefficients']
% };
% 
% % Add the textbox
% annotation('textbox', [0.14, 0.54, 0.55, 0.3], 'String', paramText, ...
%     'Interpreter', 'latex', 'FontSize', 16, 'EdgeColor', 'none');

set(gca,'color','[.8,.8,.8]');
set(gcf,'color','[1,1,1]');
set(gcf, 'InvertHardcopy', 'off')
title(['$\tau=1$, $\quad V_v(10)=$ ',num2str(Vv(end)),'$\quad H(10)=$ ',num2str(H(end))],'Interpreter','latex','FontSize',16)
%saveas(gcf,'Figure2B.eps','epsc')