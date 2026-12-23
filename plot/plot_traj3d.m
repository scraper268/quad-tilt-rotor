function plot_traj3d(uu)
% PLOT_TRAJ3D  3차원 궤적 플롯 - figure(2)
%   파랑 실선: 실제, 빨강 일점쇄선: reference
%
%   Simulink: Interpreted MATLAB Function 블록, 식 plot_traj3d(u),
%             Output dimensions 0, Sample time은 이산값(예: 0.05)으로 둘 것
%   uu : plot_states와 같은 59x1 벡터 (1:3, 19:21, 54만 사용)
%
%   전체 이력은 base workspace의 traj_log 에 저장됨 (한 행 = 한 스텝)
%     열: t, x, y, z, x_c, y_c, z_c   (z는 고도, 위쪽 +)

    persistent H h_act h_ref

    uu = uu(:);
    t  = uu(54);

    % ---------------- 이력 행렬에 행 추가 ----------------
    % 현재 시각 이후의 행은 이전 실행 또는 중복 호출이므로 버림
    if ~isempty(H)
        H(H(:,1) >= t, :) = [];
    end
    H = [H; t, uu(1), uu(2), -uu(3), uu(19), uu(20), -uu(21)];
    assignin('base', 'traj_log', H);

    % ---------------- figure 생성 (시작 시, 또는 창이 닫혔을 때) ----------------
    if t == 0 || isempty(h_act) || ~ishandle(h_act)
        figure(2), clf
        h_act = plot3(NaN, NaN, NaN, 'b');  hold on, grid on
        h_ref = plot3(NaN, NaN, NaN, 'r-.');
        xlabel('North x (m)'), ylabel('East y (m)'), zlabel('Altitude (m)')
        legend('actual', 'reference')
        view(-50, 40)
        xlim([0 1500]), ylim([-300 300]), zlim([0 170])
        xticks(0:250:1500), yticks(-300:100:300)
    end

    % ---------------- 행렬 전체로 선 갱신 ----------------
    set(h_act, 'XData', H(:,2), 'YData', H(:,3), 'ZData', H(:,4))
    set(h_ref, 'XData', H(:,5), 'YData', H(:,6), 'ZData', H(:,7))
    drawnow limitrate
end
