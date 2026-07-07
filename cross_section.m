    clc; clear;

% === Batas wilayah (Teluk Tomini) ===
nFull = 3;
wFull = 119;
sFull = -2.5;
eFull = 128.5;

% === Parameter Cross-Section ===
% Meridional
target_lon = 123;
lat_min = -0.6;
lat_max = 0.5;

% Zonal
target_lat = 1.5;
lon_min = 125.3;
lon_max = 127.5;

% === Baca Data Batimetri GEBCO ===
file = 'gebco_2024_n5.0_s-5.0_w115.0_e130.0.nc'; % Ganti nama file jika perlu
outputFolder = 'C:\tomini\output';
lon = ncread(file, 'lon');
lat = ncread(file, 'lat');
elev = ncread(file, 'elevation'); % [lon x lat]

% Ekstrak subset wilayah Teluk Tomini
lon_idx = find(lon >= wFull & lon <= eFull);
lat_idx = find(lat >= sFull & lat <= nFull);
lon_sub = lon(lon_idx);
lat_sub = lat(lat_idx);
elev_sub = elev(lon_idx, lat_idx);

% Buat meshgrid untuk plotting
[Lon, Lat] = meshgrid(lon_sub, lat_sub);

% === Plot Peta ===
figure('Position', [100 100 1000 700]);
set(gcf, 'Position', get(0, 'Screensize'))

% Colormap Python (optional)
cmap = getPyPlot_cMap('Blues_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');

% Proyeksi peta
m_proj('mercator', 'lon', [wFull eFull], 'lat', [sFull nFull]);

% Plot batimetri
m_contourf(Lon, Lat, elev_sub', 100, 'LineColor', 'none');
shading flat;
colormap(cmap);
caxis([-6000 0]); % sesuaikan dengan kedalaman

% Garis pantai GSHHS
m_gshhs_i('patch', [.8 .8 .8], 'edgeColor', [.3 .3 .3], 'linewidth', 0.5);
m_grid('box','fancy','linestyle', 'none','xtick',10,'ytick',6, 'tickdir', 'in', 'fontsize', 10);

hold on;

% === Plot Lintasan Cross-Section ===
% Meridional
m_plot([lon_min lon_max], [target_lat target_lat], 'r-', 'LineWidth', 2);
m_text(mean([lon_min lon_max]), target_lat + 0.3, 'Meridional Section', ...
    'color', 'r', 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

% Zonal
m_plot([target_lon target_lon], [lat_min lat_max], 'r-', 'LineWidth', 2);
m_text(target_lon + 0.2, mean([lat_min lat_max]), 'Zonal Section', ...
    'color', 'r', 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
% Label untuk Teluk Tomini (Tomini Bay)
m_text(122.2, 0, 'Tomini Bay', ...
    'FontSize', 9, 'Color', 'k', ...
    'HorizontalAlignment', 'center');

% Label untuk Laut Maluku 
m_text(125.5, -0.7, 'Molucca Sea', ...
    'FontSize', 9, 'Color', 'k', ...
    'HorizontalAlignment', 'center');

% === Colorbar di kanan ===
h = colorbar('eastoutside');
h.Label.String = 'Depth (m)';
h.Label.FontSize = 11;

% === Label Latitude & Longitude ===
annotation('textbox', [0.47, 0.05, 0.1, 0.03], 'String', 'Longitude', ...
    'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 11);
annotation('textbox', [0.11, 0.43, 0.1, 0.03], 'String', 'Latitude', ...
    'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
    'Rotation', 90, 'FontSize', 11);

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'cross_section.png'), 'Resolution', 300);