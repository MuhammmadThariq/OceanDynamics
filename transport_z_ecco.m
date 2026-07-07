clc; clear;

% === Load Data ===
outputFolder = 'C:\tomini\output';
file = 'eccoTransport.nc';
lon = ncread(file, 'longitude');
lat = ncread(file, 'latitude');
depth = ncread(file, 'Z');
uo = ncread(file, 'EVEL');
uo = permute(uo, [2 1 3 4]);
ncdisp(file);

% === Parameter Cross-Section ===
target_lon = 123;
lat_min = -0.6;
lat_max = 0.5;
depth_max = 50;

[~, idx_lon] = min(abs(lon - target_lon));
lat_idx = find(lat >= lat_min & lat <= lat_max);
depth_mask = depth <= depth_max;

% === Hitung Luas Sel ===
% Perbaikan potensi di sini jika gridding depth tidak seragam
dy = deg2km(abs(diff(lat(lat_idx))));
dy = [dy; dy(end)] * 1000; % Konversi ke meter

depth_relevant = depth(depth_mask);
dz = zeros(size(depth_relevant));

% Hitung dz untuk lapisan pertama (dari permukaan ke tengah lapisan pertama)
% Asumsi permukaan adalah 0m
if ~isempty(depth_relevant)
    dz(1) = depth_relevant(1) + (depth_relevant(2) - depth_relevant(1)) / 2;
    % Jika hanya ada satu lapisan yang relevan
    if length(depth_relevant) == 1
        dz(1) = depth_max - depth_relevant(1) + (depth_relevant(1) - (depth(find(depth < depth_relevant(1), 1, 'last'))));
    end
    % Hitung dz untuk lapisan tengah
    for k = 2:length(depth_relevant)-1
        dz(k) = (depth_relevant(k+1) - depth_relevant(k-1)) / 2;
    end
    % Hitung dz untuk lapisan terakhir (dari tengah lapisan terakhir ke depth_max)
    if length(depth_relevant) > 1
        dz(end) = (depth_relevant(end) - depth_relevant(end-1)) / 2 + (depth_max - depth_relevant(end));
    end
else
    error('No relevant depth points found within depth_max. Check depth_max and depth variable.');
end

[DY, DZ] = meshgrid(dy, dz);
area = DY .* DZ;

% === Hitung Transport per Bulan ===
nTime = size(uo, 4);
total_transport = nan(nTime, 1);

for t = 1:nTime
    uo_section = squeeze(uo(lat_idx, idx_lon, depth_mask, t)); 
  
    [DY_correct, DZ_correct] = meshgrid(dz, dy); % dz jadi kolom, dy jadi baris
    area_correct = DY_correct .* DZ_correct; % area_correct akan berdimensi [length(dy) x length(dz)] = [N_lat x N_depth]
   
    transport = uo_section .* area_correct; % Gunakan area_correct

    total_transport(t) = sum(transport(:), 'omitnan') / 1e6;
end

% === Setup Tahun ===
start_year = 2010;
n_years = 8;
monthly_matrix = reshape(total_transport(1:12*n_years), [12, n_years]);

% === Hitung Climatology Bulanan ===
monthly_climatology = mean(monthly_matrix, 2); % Rata-rata per baris (per bulan)

% === Cari y-limits tetap ===
ymin = min(monthly_matrix(:));
ymax = max(monthly_matrix(:));
buffer = 0.1 * (ymax - ymin); 
yrange = [ymin-buffer, ymax+buffer];

% === Plot ===
figure;
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

xq = linspace(1, 12, 100);  % Titik interpolasi halus

for i = 1:n_years
    subplot(5, 2, i);
    
    x = 1:12;
    y = monthly_matrix(:, i);
    
    y_smooth = spline(x, y, xq);
    
    plot(xq, y_smooth, 'b-', 'LineWidth', 2);  % Kurva halus
    hold on;

    title_str = sprintf('Year %d', start_year + i - 1);
    title(title_str);
    xlabel('Month'); ylabel('Transport (Sv)');
    xlim([1 12]); ylim(yrange);
    xticks(1:12);
    xticklabels({'J','F','M','A','M','J','J','A','S','O','N','D'});
    yline(0, '--k');
    grid on;
end
sgtitle(['ECCO Zonal Transport at 123°E (' num2str(lat_min) '° to ' num2str(lat_max) '°), 2010–2019']);

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Transport_Z_ECCO.png'), 'Resolution', 300);
