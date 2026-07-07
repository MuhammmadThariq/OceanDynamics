% =========================================================================
%   Line Plot Monthly Climatology Chlorophyll-a (mg m^-3) Teluk Tomini
% =========================================================================
clc; clear;

%% ------------------ Load Data dari NetCDF ------------------
file = 'C:\tomini\chlorOC.nc';
outputFolder = 'C:\tomini\output';
lat = ncread(file, 'latitude');      % [240x1]
lon = ncread(file, 'longitude');     % [288x1]
chl = ncread(file, 'CHL');           % [288 x 240 x 120]

% Ubah ke [lat x lon x time]
chl = permute(chl, [2 1 3]);         % [240 x 288 x 120]

% Bersihkan nilai tidak valid
chl(chl < 0 | chl > 100) = NaN;

%% ================================================= TELUK TOMINI =================================================

%% ------------------ Subset Area (Teluk Tomini) ------------------
n = 2;
s = -2;
w = 119.5;
e = 126;

lat_idx = find(lat >= s & lat <= n);
lon_idx = find(lon >= w & lon <= e);

lat_sub = lat(lat_idx);
lon_sub = lon(lon_idx);
chl_sub = chl(lat_idx, lon_idx, :);    % [lat x lon x time]

%% ------------------ Hitung Monthly Climatology ------------------
chl_monthly = nan(12,1);

for m = 1:12
    idx = m:12:size(chl_sub,3);  % index bulan ke-m tiap tahun
    chl_mean_m = mean(chl_sub(:,:,idx), 3, 'omitnan');  % rata-rata spasial bulanan
    chl_monthly(m) = mean(chl_mean_m(:), 'omitnan');    % rata-rata semua grid dalam area
end

%% ------------------ Plotting ------------------
months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", ...
          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

figure('Color','w');
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

plot(1:12, chl_monthly, 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.2 0.6 0.8]);
xlim([1 12]);
xticks(1:12);
xticklabels(months);
ylabel('Chlorophyll-a (mg m^{-3})', 'FontSize', 11);
% title('Monthly Climatology Chlorophyll-a (2010–2019) – Teluk Tomini', 'FontWeight','bold');
grid on;

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_Chlor_Tomini.png'), 'Resolution', 300);

%% ================================================= LAUT MALUKU =================================================
%% ------------------ Subset Area (Laut Maluku) ------------------
n = 3;
w = 123.6;
s = -1.8;
e = 127.8;

lat_idx = find(lat >= s & lat <= n);
lon_idx = find(lon >= w & lon <= e);

lat_sub = lat(lat_idx);
lon_sub = lon(lon_idx);
chl_sub = chl(lat_idx, lon_idx, :);    % [lat x lon x time]

%% ------------------ Hitung Monthly Climatology ------------------
chl_monthly = nan(12,1);

for m = 1:12
    idx = m:12:size(chl_sub,3);  % index bulan ke-m tiap tahun
    chl_mean_m = mean(chl_sub(:,:,idx), 3, 'omitnan');  % rata-rata spasial bulanan
    chl_monthly(m) = mean(chl_mean_m(:), 'omitnan');    % rata-rata semua grid dalam area
end

%% ------------------ Plotting ------------------
months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", ...
          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

figure('Color','w');
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
plot(1:12, chl_monthly, 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.2 0.6 0.8]);
xlim([1 12]);
xticks(1:12);
xticklabels(months);
ylabel('Chlorophyll-a (mg m^{-3})', 'FontSize', 11);
% title('Monthly Climatology Chlorophyll-a (2010–2019) – Laut Maluku', 'FontWeight','bold');
grid on;

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_Chlor_Maluku.png'), 'Resolution', 300);