close all; clear; clc;

N_00 = imread('data/1N_00.jpg');
XN_00 = imread('data/XN_00.jpg');
XN_30 = imread('data/XN_30.jpg');
XN_60 = imread('data/XN_60.jpg');
XN_90 = imread('data/XN_90.jpg');
XN_120 = imread('data/XN_120.jpg');
XN_150 = imread('data/XN_150.jpg');
XN_180 = imread('data/XN_180.jpg');
N_scale = imread('data/1N_00_scale.jpg');
XN_scale = imread('data/XN_00_scale.jpg');

% figure('WindowState', 'maximized'); 
% subplot(2,4,1); imshow(N_00);   title('N 00');
% subplot(2,4,2); imshow(XN_00);  title('XN 00');
% subplot(2,4,3); imshow(XN_30);  title('XN 30');
% subplot(2,4,4); imshow(XN_60);  title('XN 60');
% subplot(2,4,5); imshow(XN_90);  title('XN 90');
% subplot(2,4,6); imshow(XN_120); title('XN 120');
% subplot(2,4,7); imshow(XN_150); title('XN 150');
% subplot(2,4,8); imshow(XN_180); title('XN 180');
[N, Z] = size(N_00);

%% PREPROCESSING
input_images = {XN_30, XN_60, XN_90, XN_120, XN_150, XN_180};
angle = [30, 60, 90, 120, 150, 180];
X_output = cell(1, 6);
interp = 'nearest';
param = 'crop'; 

for i = 1:6
    img_rot = imrotate(input_images{i}, angle(i), interp, param);
    % if i == 1      % For image X_30
    %     %img_rot = circshift(img_rot, [0, 0]); 
    % elseif i == 3  % For image X_90
    %     %img_rot = circshift(img_rot, [-8, -35]); 
    % elseif i == 5  % For image X_150
    %     %img_rot = circshift(img_rot, [23, -50]); 
    % end
    mask = imrotate(ones(size(XN_30,1,2)), angle(i), interp, param);
    mask = uint8(1-mask*255);
    img_rot(:,:,1) = (img_rot(:,:,1)+mask*255);
    
    X_output{i} = img_rot;
end

X_30  = X_output{1};
X_60  = X_output{2};
X_90  = X_output{3};
X_120 = X_output{4};
X_150 = X_output{5};
X_180 = X_output{6};

figure('WindowState', 'maximized'); 
subplot(2,4,1); imshow(XN_00);   title('XN 0° (reference)');
subplot(2,4,2); imshow(X_30);  title('XN 30° (rotated by 30°)');
subplot(2,4,3); imshow(X_60);  title('XN 60° (rotated by 60°)');
subplot(2,4,4); imshow(X_90);  title('XN 90° (rotated by 90°)');
subplot(2,4,5); imshow(X_120); title('XN 120° (rotated by 120°)');
subplot(2,4,6); imshow(X_150); title('XN 150° (rotated by 150°)');
subplot(2,4,7); imshow(X_180); title('XN 180° (rotated by 180°)');
subplot(2,4,8); imshow(N_00);   title('1N 0° (plane-polarised light)');

X_150 = circshift(X_150, [13, -50]);
X_90 = circshift(X_90, [-8, -35]);      
X_120 = circshift(X_120, [0, -40]);
X_30 = circshift(X_30, [-10, -7]);
N_00 = circshift(N_00, [4, 0]);

image_stack = cat(4, XN_00, X_30, X_90, X_120, X_150);
%implay(image_stack);

%% ---- ANALYSIS AREA --------------
[H, W, ~] = size(XN_00);
mask_XN_00 = true(H, W);
mask_30 = imrotate(ones(H, W), 30, 'nearest', 'crop') > 0;
mask_30 = circshift(mask_30, [-10, -7]);
mask_90 = imrotate(ones(H, W), 90, 'nearest', 'crop') > 0;
mask_90 = circshift(mask_90, [-8, -35]);
mask_120 = imrotate(ones(H, W), 120, 'nearest', 'crop') > 0;
mask_120 = circshift(mask_120, [0, -40]);
mask_150 = imrotate(ones(H, W), 150, 'nearest', 'crop') > 0;
mask_150 = circshift(mask_150, [13, -50]);
mask_N_00 = true(H, W);
mask_N_00 = circshift(mask_N_00, [4, 0]);

geometry_area = mask_XN_00 & mask_30 & mask_90 & mask_120 & mask_150 & mask_N_00;
margin_top = 13; margin_bottom = 10;
safe_frame = false(H, W);
safe_frame((margin_top + 1):(H - margin_bottom), 1:W) = true;
analysis_area = geometry_area & safe_frame;

figure('WindowState', 'maximized');
subplot(2,3,1); imshow(imoverlay(XN_00, ~analysis_area, [1 0 0])); title('XN 0° + mask');
subplot(2,3,2); imshow(imoverlay(X_30,  ~analysis_area, [1 0 0])); title('XN 30° + mask');
subplot(2,3,3); imshow(imoverlay(X_90,  ~analysis_area, [1 0 0])); title('XN 90° + mask');
subplot(2,3,4); imshow(imoverlay(X_120, ~analysis_area, [1 0 0])); title('XN 120° + mask');
subplot(2,3,5); imshow(imoverlay(X_150, ~analysis_area, [1 0 0])); title('XN 150° + mask');
subplot(2,3,6); imshow(imoverlay(N_00,  ~analysis_area, [1 0 0])); title('1N 0° + mask');
%% ------------- ANALYSIS ----------------
rmin = min(image_stack(:,:,1,:),[],4);
gmin = min(image_stack(:,:,2,:),[],4);
bmin = min(image_stack(:,:,3,:),[],4);

rmax = max(image_stack(:,:,1,:),[],4);
gmax = max(image_stack(:,:,2,:),[],4);
bmax = max(image_stack(:,:,3,:),[],4);

%% ---------- MICA -------------------
mica_org = (N_00(:,:,1) > 70 & N_00(:,:,2) > 70 & N_00(:,:,3) > 70) ...
    & (N_00(:,:,1) < 200 & N_00(:,:,2) < 200 & N_00(:,:,3) < 200) ...
    & analysis_area;

max_RGB = cat(3, rmax, gmax, bmax);

max_HSV = rgb2hsv(max_RGB);
S_saturation = max_HSV(:,:,2); 
V_brightness   = max_HSV(:,:,3);

mica = (S_saturation > 0.45) & (V_brightness > 0.3) & analysis_area;

mica = mica & mica_org;
mica = bwareaopen(mica, 1000);    
mica = imclose(mica, strel('disk', 35));   
mica = medfilt2(mica,[25,25]);

figure('WindowState', 'maximized'); 
subplot(1,2,1); imshow(imoverlay(XN_00,~analysis_area));
%imshow(S_saturation); colorbar;
subplot(1,2,2); 
a = imoverlay(XN_00, mica);
imshow(imoverlay(N_00,mica)); 
%% ------------------- GLAUCONITE --------------
R_1N = double(N_00(:,:,1));
G_1N = double(N_00(:,:,2));
B_1N = double(N_00(:,:,3));
R_XN = double(XN_00(:,:,1));
G_XN = double(XN_00(:,:,2));
B_XN = double(XN_00(:,:,3));

glauconite_org = (G_1N - R_1N > 10) & (G_1N - B_1N > 15) & (G_1N < 180) & (G_1N > 30) & analysis_area;

glauconite_XN00 = (G_XN - B_XN > 15) & (abs(G_XN - R_XN) < 35) & ...
    (G_XN < 200) & (G_XN > 20) & (B_XN < 160) & analysis_area;

glauconite_mask = glauconite_org & glauconite_XN00;

glauconite = imclose(glauconite_mask,ones(7));
glauconite = imopen(glauconite,ones(9));
glauconite = bwareaopen(glauconite, 1000); 
glauconite = imclose(glauconite, strel('disk', 40));   
glauconite = imfill(glauconite, 'holes');       
glauconite = medfilt2(glauconite, [25,25]);

figure('WindowState', 'maximized');
subplot(1,2,1); imshow(N_00);
subplot(1,2,2); imshow(imoverlay(N_00, glauconite, [0 1 0]));

%% ----------- QUARTZ -----------
quartz_org = (N_00(:,:,1) > 90 & N_00(:,:,2) > 90 & N_00(:,:,3) > 90) ...
    & analysis_area;

max_RGB = cat(3, rmax, gmax, bmax);
max_channel = max(max_RGB, [], 3);
min_channel = min(max_RGB, [], 3);
gray_mask = (max_channel - min_channel) < 30;

quartz = (rmin < 55 & gmin < 55 & bmin < 55) & (rmax > 200 & gmax > 180 & bmax > 200) & analysis_area; 
quartz = quartz & gray_mask;
quartz = imreconstruct(quartz, quartz_org);
quartz = medfilt2(quartz,[25,25]);
quartz = bwareaopen(quartz, 500); 
quartz_smooth = medfilt2(quartz, [15,15]);

max_size = 400; 
all_filled = imfill(quartz_smooth, 'holes');
holes_only = all_filled & ~quartz_smooth;
small_holes = bwareafilt(holes_only, [0, max_size]);
quartz = quartz_smooth | small_holes;
quartz = bwareaopen(quartz, 400);

quartz = quartz & ~glauconite & ~mica & analysis_area;
figure('WindowState', 'maximized'); 
subplot(1,2,1); imshow(N_00); imshow(imoverlay(N_00,~analysis_area)); 
subplot(1,2,2); imshow(imoverlay(N_00,quartz));
%% Visualisation of the analysis
rest_of_image = analysis_area & ~quartz & ~glauconite & ~mica;
RGB_overlay = imoverlay(N_00, quartz, [0, 1, 1]);
RGB_overlay = imoverlay(RGB_overlay, glauconite, [0, 1, 0]);
RGB_overlay = imoverlay(RGB_overlay, mica, [1, 0, 1]);
RGB_overlay = imoverlay(RGB_overlay, rest_of_image, [0, 0, 1]);
RGB_overlay = imoverlay(RGB_overlay, ~analysis_area, [1, 0, 0]);

figure('Name', 'Final segmentation result', 'WindowState', 'maximized');
imshow(RGB_overlay); title('Final segmentation result');

legend_colors = [
    0, 1, 1;  
    0, 1, 0;  
    1, 0, 1;  
    0, 0, 1;  
    1, 0, 0   
];
legend_labels = ["Quartz", "Glauconite", "Mica", "Rest of the rock / background", "Excluded area"];
hold on;
for ii = 1:length(legend_labels)
    scatter(NaN, NaN, 1, legend_colors(ii,:), 'filled', 'DisplayName', legend_labels{ii});
end
hold off;
legend('Location', 'eastoutside', 'FontSize', 10);

%% Area calculation
area_scale = (100 / 180) * (100 / 180);

px_quartz      = sum(quartz(:));
px_glauconite  = sum(glauconite(:));
px_mica       = sum(mica(:));
px_rest     = sum(rest_of_image(:));
px_total  = sum(analysis_area(:));

% Area conversion [um^2]
um_quartz      = px_quartz * area_scale;
um_glauconite  = px_glauconite * area_scale;
um_mica       = px_mica * area_scale;
um_rest     = px_rest * area_scale;
um_total  = px_total * area_scale;

% Percentage shares [%]
pct_quartz     = (px_quartz / px_total) * 100;
pct_glauconite = (px_glauconite / px_total) * 100;
pct_mica      = (px_mica / px_total) * 100;
pct_rest    = (px_rest / px_total) * 100;

fprintf('Component     | Area [px]         | Area [µm^2]         | Share [%%]\n');
fprintf('------------------------------------------------------------------\n');
fprintf('Quartz        | %17.2f | %19.2f | %9.2f%%\n', px_quartz, um_quartz, pct_quartz);
fprintf('Glauconite    | %17.2f | %19.2f | %9.2f%%\n', px_glauconite, um_glauconite, pct_glauconite);
fprintf('Mica          | %17.2f | %19.2f | %9.2f%%\n', px_mica, um_mica, pct_mica);
fprintf('Rest of rock  | %17.2f | %19.2f | %9.2f%%\n', px_rest, um_rest, pct_rest);
fprintf('------------------------------------------------------------------\n');
fprintf('Total         | %17.2f | %19.2f | %9.2f%%\n', px_total, um_total, 100.00);

