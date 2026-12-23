function plot_states(uu, P)
% PLOT_STATES  상태/명령 시계열 플롯 - figure(1), 5x3
%   파랑 실선: 실제, 초록 점선: 추정, 빨강 일점쇄선: 명령
%
%   Simulink: Interpreted MATLAB Function 블록, 식 plot_states(u, Quad_tilt),
%             Output dimensions 0, Sample time은 이산값(예: 0.05)으로 둘 것
%
%   uu (59x1), 각도는 rad
%     1:3   Xe  (6DoF)   North, East, Down (m)
%     4:6   Vb  (6DoF)   u, v, w (m/s), 여기서는 안 씀
%     7:9   Euler (6DoF) phi, theta, psi
%     10:12 omega (6DoF) p, q, r (rad/s)
%     13:15 Va, alpha, beta
%     19:30 명령: x, y, Down, Va, alpha, beta, phi, theta, chi(=psi), p, q, r
%     31:42 추정: x, y, Down, Va, alpha, beta, phi, theta, chi, p, q, r
%     54    t (s)
%     55:57 mu, gamma, chi
%     58:59 mu_c, gamma_c
%   P : 이득 c01_nonlin ~ c33_nonlin 이 든 구조체 (없으면 제목 생략)
%
%   전체 이력은 base workspace의 state_log 에 저장됨 (한 행 = 한 스텝)
%     열 1: t, 열 2:16 실제, 열 17:31 추정, 열 32:46 명령
%     각 15열 순서: x y z Va chi gamma mu alpha beta p q r phi theta psi
%     z는 고도(위쪽 +), 각도는 deg

    persistent H h_act h_est h_cmd

    N     = 15;          % 신호 개수
    N_EST = 12;          % 추정값까지 그리는 신호 개수 (phi, theta, psi는 제외)
    R2D   = 180/pi;
    names = {'x','y','z','V_a','\chi','\gamma','\mu','\alpha','\beta', ...
             'p','q','r','\phi','\theta','\psi'};

    uu = uu(:);
    t  = uu(54);

    % ---------------- 이번 스텝 값 (1x15) ----------------
    act = [uu(1), uu(2), -uu(3), uu(13), ...
           R2D*[uu(57), uu(56), uu(55), uu(14), uu(15), ...
                uu(10), uu(11), uu(12), uu(7), uu(8), uu(9)]];
    est = [uu(31), uu(32), -uu(33), uu(34), ...
           R2D*[uu(39), NaN, NaN, uu(35), uu(36), ...
                uu(40), uu(41), uu(42), uu(37), uu(38), NaN]];
    cmd = [uu(19), uu(20), -uu(21), uu(22), ...
           R2D*[uu(27), uu(59), uu(58), uu(23), uu(24), ...
                uu(28), uu(29), uu(30), uu(25), uu(26), uu(27)]];

    % ---------------- 이력 행렬에 행 추가 ----------------
    % 현재 시각 이후의 행은 이전 실행 또는 중복 호출이므로 버림
    if ~isempty(H)
        H(H(:,1) >= t, :) = [];
    end
    H = [H; t, act, est, cmd];
    assignin('base', 'state_log', H);

    % ---------------- figure 생성 (시작 시, 또는 창이 닫혔을 때) ----------------
    if t == 0 || isempty(h_act) || ~all(ishandle(h_act))
        figure(1), clf
        h_act = zeros(1,N);  h_est = zeros(1,N_EST);  h_cmd = zeros(1,N);
        for i = 1:N
            subplot(5,3,i), hold on
            h_act(i) = plot(NaN, NaN, 'b');
            if i <= N_EST
                h_est(i) = plot(NaN, NaN, 'g--');
            end
            h_cmd(i) = plot(NaN, NaN, 'r-.');
            ylabel(names{i}, 'Rotation', 0)
        end
        if nargin > 1 && isfield(P, 'c01_nonlin')
            sgtitle(gain_title(P), 'FontSize', 15)
        end
    end

    % ---------------- 행렬 전체로 선 갱신 ----------------
    for i = 1:N
        set(h_act(i), 'XData', H(:,1), 'YData', H(:, 1+i))
        if i <= N_EST
            set(h_est(i), 'XData', H(:,1), 'YData', H(:, 1+N+i))
        end
        set(h_cmd(i), 'XData', H(:,1), 'YData', H(:, 1+2*N+i))
    end
    drawnow limitrate
end

% 루프별 이득 제목: C_1 (x,y,z), C_2 (Va,chi,gamma), C_3 (mu,alpha,beta), C_4 (p,q,r)
function s = gain_title(P)
    s = '';
    for k = 1:4
        C = [P.(sprintf('c%d1_nonlin', k-1));
             P.(sprintf('c%d2_nonlin', k-1));
             P.(sprintf('c%d3_nonlin', k-1))];
        s = [s, sprintf('C_%d = %s  ', k, mat2str(C, 3))]; %#ok<AGROW>
    end
end
