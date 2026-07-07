
% === Load Data ===
outputFolder = 'C:\tomini\output';
file = 'glorysTransport.nc';
lon = ncread(file, 'longitude');
lat = ncread(file, 'latitude');
depth = ncread(file, 'depth');
vo = ncread(file, 'vo');  % [lon x lat x depth x time]
vo = permute(vo, [2 1 3 4]); % [lat x lon x depth x time]
ncdisp(file);

% === Parameter Cross-Section ===
target_lat = 1.5;
lon_min = 125.3;
lon_max = 127.5;
depth_max = 5;

% === Cari Indeks Posisi ===
[~, idx_lat] = min(abs(lat - target_lat));
lon_idx = find(lon >= lon_min & lon <= lon_max);
depth_mask = depth <= depth_max;

% === Hitung Luas Sel ===
% dx: beda bujur dalam meter (per grid lon)
dx = deg2km(abs(diff(lon(lon_idx)))) * 1000;  % meter
dx = [dx; dx(end)];  % agar panjangnya sesuai jumlah grid

% dz: beda kedalaman per grid
depth_relevant = depth(depth_mask);
dz = zeros(size(depth_relevant));

% dz pertama
if ~isempty(depth_relevant)
    dz(1) = depth_relevant(1) + (depth_relevant(2) - depth_relevant(1)) / 2;
    if length(depth_relevant) == 1
        dz(1) = depth_max - depth_relevant(1);
    end
    for k = 2:length(depth_relevant)-1
        dz(k) = (depth_relevant(k+1) - depth_relevant(k-1)) / 2;
    end
    if length(depth_relevant) > 1
        dz(end) = (depth_relevant(end) - depth_relevant(end-1)) / 2 + (depth_max - depth_relevant(end));
    end
else
    error('No relevant depth points found within depth_max. Check depth_max and depth variable.');
end

% Buat matriks area [lon x depth]
[DX, DZ] = meshgrid(dx, dz);
area = DX .* DZ;

% === Hitung Transport per Bulan ===
nTime = size(vo, 4);
total_transport = nan(nTime, 1);

for t = 1:nTime
    vo_section = squeeze(vo(idx_lat, lon_idx, depth_mask, t)); % [lon x depth]
    vo_section = vo_section';  % jadi [depth x lon] agar cocok dengan area

    transport = vo_section .* area;  % m3/s
    total_transport(t) = sum(transport(:), 'omitnan') / 1e6;  % Sv
end

% === Setup Tahun ===
start_year = 2010;
n_years = floor(nTime / 12);
monthly_matrix = reshape(total_transport(1:12*n_years), [12, n_years]);

% === Hitung Climatology Bulanan ===
monthly_climatology = mean(monthly_matrix, 2);

% === Cari y-limits tetap ===
ymin = min(monthly_matrix(:));
ymax = max(monthly_matrix(:));
buffer = 0.1 * (ymax - ymin); 
yrange = [ymin-buffer, ymax+buffer];

% === Plot ===
figure;
set(gcf, 'Position', get(0, 'Screensize'))

xq = linspace(1, 12, 100);

for i = 1:n_years
    subplot(ceil(n_years/2), 2, i);
    
    x = 1:12;
    y = monthly_matrix(:, i);
    
    y_smooth = spline(x, y, xq);
    
    plot(xq, y_smooth, 'b-', 'LineWidth', 2); hold on;
    
    current_year_data = monthly_matrix(:, i);
    title(sprintf('Year %d', start_year + i - 1));
    xlabel('Month'); ylabel('Transport (Sv)');
    xlim([1 12]); ylim(yrange);
    xticks(1:12);
    xticklabels({'J','F','M','A','M','J','J','A','S','O','N','D'});
    yline(0, '--k');
    grid on;
end

sgtitle(['GLORYS Meridional Transport at ' num2str(target_lat) '°N (' num2str(lon_min) '° to ' num2str(lon_max) ...
    '°), Depth ≤ ' num2str(depth_max) ' m']);

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Transport_M_GLORYS.png'), 'Resolution', 300);