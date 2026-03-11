% COMP113/ENG112 Computer Technology and Programming 
% Programming Project Assignment
% Copyright (c) 2026 Ada Paşa Kocaman
% All rights reserved.
% Project Topic: Practical Engineering Tool - Ballistic Trajectory Analyzer

clear; clc; close all;

%% --- PHASE 1: DATA INPUT & ERROR HANDLING --- [cite: 18, 22, 38]
fprintf('====================================================\n');
fprintf('     ADVANCED BALLISTIC TRAJECTORY SIMULATOR        \n');
fprintf('====================================================\n');

% [cite: 22, 38] Loop for robust input validation
v0 = -1;
while v0 <= 0
    v0 = input('Enter Initial Velocity (m/s) [Positive value]: ');
    if v0 <= 0, fprintf('>> Error: Velocity must be greater than 0.\n'); end
end

theta_deg = -1;
while theta_deg < 0 || theta_deg > 90
    theta_deg = input('Enter Launch Angle (0-90 degrees): ');
    if theta_deg < 0 || theta_deg > 90
        fprintf('>> Error: Angle must be between 0 and 90.\n');
    end
end

%  New Feature: Wind Acceleration (Not covered in class)
fprintf('\n--- Environmental Settings ---\n');
wind_accel = input('Enter Wind Acceleration (m/s^2) [- for headwind, + for tailwind]: ');

%% --- PHASE 2: PARAMETERS & INITIALIZATION --- [cite: 22, 29]
g = 9.81;       % Gravitational acceleration (m/s^2)
dt = 0.05;      % Time step for animation
t = 0;          % Initial time
y = 0;          % Initial vertical position
path_x = [];    %  Array for X coordinates
path_y = [];    %  Array for Y coordinates

%% --- PHASE 3: ANIMATION & CALCULATION LOOP --- [cite: 22, 24]
fig = figure('Color', 'w', 'Name', 'Ballistic Analysis HUD');
hold on; grid on;
xlabel('Horizontal Range (m)');
ylabel('Vertical Height (m)');

% [cite: 24] Plotting handles for animation
traj_line = plot(NaN, NaN, 'b-', 'LineWidth', 1.5);
projectile_point = plot(NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 8);

% [cite: 24] Heads-Up Display (HUD) for real-time data
hud_text = text(0.65, 0.95, '', 'Units', 'normalized', 'FontSize', 10, ...
    'BackgroundColor', 'w', 'EdgeColor', 'k', 'FontName', 'Monospaced');

%  Main calculation loop
while y >= 0
    % [cite: 22, 23] Call modular function with wind effect
    [new_x, new_y] = calculate_coordinates(v0, theta_deg, t, g, wind_accel);
    
    % Break loop if projectile hits the ground
    if new_y < 0, break; end 
    
    % Store coordinates 
    path_x = [path_x, new_x];
    path_y = [path_y, new_y];
    
    % Update animation elements [cite: 24]
    set(traj_line, 'XData', path_x, 'YData', path_y);
    set(projectile_point, 'XData', new_x, 'YData', new_y);
    
    % Update HUD [cite: 21]
    info_str = sprintf(['--- LIVE DATA ---\n', ...
                        'Time: %5.2f s\n', ...
                        'Dist: %5.2f m\n', ...
                        'Hght: %5.2f m'], t, new_x, new_y);
    set(hud_text, 'String', info_str);
    
    % Adjust axis dynamically
    axis([0 max(path_x)+20 0 max(path_y)+10]);
    
    drawnow; % Force MATLAB to update the plot
    t = t + dt;
    y = new_y;
end

%% --- PHASE 4: FINAL RESULTS & OUTPUT --- [cite: 21, 24]
plot(path_x(end), path_y(end), 'rx', 'MarkerSize', 12, 'LineWidth', 2);
text(path_x(end), path_y(end)+2, ' IMPACT', 'Color', 'r', 'FontWeight', 'bold');

fprintf('\n================ SIMULATION RESULTS ================\n');
fprintf('Total Flight Duration : %.2f seconds\n', t);
fprintf('Total Horizontal Range: %.2f meters\n', path_x(end));
fprintf('Maximum Height Reached: %.2f meters\n', max(path_y));
fprintf('====================================================\n');

%% --- MODULAR FUNCTION DEFINITION --- [cite: 22, 23]
function [x, y] = calculate_coordinates(v0, angle_deg, t, g, aw)
    %  This function ensures modular program design.
    %  Logic includes wind acceleration (aw) as a new feature.
    
    theta_rad = deg2rad(angle_deg);
    
    % X Position: v0_x * t + 0.5 * a_wind * t^2
    x = (v0 * cos(theta_rad) * t) + (0.5 * aw * t^2);
    
    % Y Position: v0_y * t - 0.5 * g * t^2
    y = (v0 * sin(theta_rad) * t) - (0.5 * g * t^2);
end