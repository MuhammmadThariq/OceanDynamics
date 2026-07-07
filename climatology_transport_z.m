
clc; clear;

% === Pengaturan File dan Parameter ===
outputFolder = 'C:/tomini/output';
target_lon = 123;
lat_min = -0.6;
lat_max = 0.5;
depth_max = 5;

% ----------------- GLORYS -----------------
file_g = 'glorysTransport.nc';
lon_g = ncread(file_g, 'longitude');
lat_g = ncread(file_g, 'latitude');
depth_g = ncread(file_g, 'depth');
uo_g = -ncread(file_g, 'uo');
uo_g = permute(uo_g, [2 1 3 4]);
time_g = ncread(file_g, 'time');

[~, idx_lon_g] = min(abs(lon_g - target_lon));
lat_idx_g = find(lat_g >= lat_min & lat_g <= lat_max);
depth_mask_g = depth_g <= depth_max;

lat_sel_g = lat_g(lat_idx_g);
depth_sel_g = depth_g(depth_mask_g);

dy_g = deg2km(diff(lat_sel_g));
dy_g(end+1) = dy_g(end);
DY_g = repmat(dy_g(:)*1000, 1, length(depth_sel_g));

dz_g = zeros(size(depth_sel_g));
if length(depth_sel_g) >= 2
    dz_g(1) = depth_sel_g(1) + (depth_sel_g(2) - depth_sel_g(1))/2;
    for k = 2:length(depth_sel_g)-1
        dz_g(k) = (depth_sel_g(k+1) - depth_sel_g(k-1))/2;
    end
    dz_g(end) = (depth_sel_g(end) - depth_sel_g(end-1))/2 + (depth_max - depth_sel_g(end));
else
    dz_g(:) = depth_max;
end
DZ_g = repmat(dz_g(:)', length(dy_g), 1);
area_g = DY_g .* DZ_g;

nTime_g = size(uo_g, 4);
total_transport_g = nan(nTime_g, 1);
for t = 1:nTime_g
    uo_sec = squeeze(uo_g(lat_idx_g, idx_lon_g, depth_mask_g, t));
    if ~isequal(size(uo_sec), size(area_g))
        error('Ukuran uo_sec dan area_g tidak cocok');
    end
    transport = uo_sec .* area_g;
    total_transport_g(t) = sum(transport(:), 'omitnan') / 1e6;
end

% ----------------- ECCO -----------------
file_e = 'eccoTransport.nc';
lon_e = ncread(file_e, 'longitude');
lat_e = ncread(file_e, 'latitude');
depth_e = ncread(file_e, 'Z');
uo_e = ncread(file_e, 'EVEL');
uo_e = permute(uo_e, [2 1 3 4]);
time_e = ncread(file_e, 'time');

[~, idx_lon_e] = min(abs(lon_e - target_lon));
lat_idx_e = find(lat_e >= lat_min & lat_e <= lat_max);
depth_mask_e = depth_e <= depth_max;

lat_sel_e = lat_e(lat_idx_e);
depth_sel_e = depth_e(depth_mask_e);

dy_e = deg2km(diff(lat_sel_e));
dy_e(end+1) = dy_e(end);
DY_e = repmat(dy_e(:)*1000, 1, length(depth_sel_e));

dz_e = zeros(size(depth_sel_e));
if length(depth_sel_e) >= 2
    dz_e(1) = depth_sel_e(1) + (depth_sel_e(2) - depth_sel_e(1))/2;
    for k = 2:length(depth_sel_e)-1
        dz_e(k) = (depth_sel_e(k+1) - depth_sel_e(k-1))/2;
    end
    dz_e(end) = (depth_sel_e(end) - depth_sel_e(end-1))/2 + (depth_max - depth_sel_e(end));
else
    dz_e(:) = depth_max;
end
DZ_e = repmat(dz_e(:)', length(dy_e), 1);
area_e = DY_e .* DZ_e;

nTime_e = size(uo_e, 4);
total_transport_e = nan(nTime_e, 1);
for t = 1:nTime_e
    uo_sec = squeeze(uo_e(lat_idx_e, idx_lon_e, depth_mask_e, t));
    if ~isequal(size(uo_sec), size(area_e))
        error('Ukuran uo_sec dan area_e tidak cocok');
    end
    transport = uo_sec .* area_e;
    total_transport_e(t) = sum(transport(:), 'omitnan') / 1e6;
end

% ----------------- Climatology Plot -----------------
n_months_g = floor(length(total_transport_g)/12)*12;
n_months_e = floor(length(total_transport_e)/12)*12;

monthly_g = reshape(total_transport_g(1:n_months_g), 12, []);
monthly_e = reshape(total_transport_e(1:n_months_e), 12, []);

clim_g = mean(monthly_g, 2);
clim_e = mean(monthly_e, 2);

figure;
set(gcf, 'Position', get(0, 'Screensize'));
plot(1:12, clim_g, 'r-', 'LineWidth', 2); hold on;
plot(1:12, clim_e, 'b-', 'LineWidth', 2);
grid on; box on;

% Korelasi
R = corr(clim_g(:), clim_e(:), 'rows','complete');

% Mean Difference
MD = mean(clim_g - clim_e);

text(1, max([clim_g, clim_e],[],'all'), ...
    sprintf('R = %.2f\n\\Delta = %.2f Sv', R, MD), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k');

xticks(1:12);
xticklabels({'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'});
% xlabel('Month');
ylabel('Transport (Sv)');
% title('Monthly Climatology of Zonal Transport at 123^\circE (0.6^\circS–0.5^\circN)');
legend('GLORYS','ECCO');

% Simpan Gambar
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_Transport_Z.png'), 'Resolution', 300);