
clc; clear;

% === Parameter Umum ===
outputFolder = 'C:/tomini/output';
target_lat = 1.5;
lon_min = 125.3;
lon_max = 127.5;
depth_max = 5;

% === GLORYS ===
file_g = 'glorysTransport.nc';
[transport_g, time_g] = calc_meridional_transport(file_g, 'vo', 'longitude', 'latitude', 'depth', 'time');

% === ECCO ===
file_e = 'eccoTransport.nc';
[transport_e, time_e] = calc_meridional_transport(file_e, 'NVEL', 'longitude', 'latitude', 'Z', 'time');

% === Setup Tahun Otomatis ===
n_months_g = length(transport_g);
n_months_e = length(transport_e);
n_years_g = floor(n_months_g / 12);
n_years_e = floor(n_months_e / 12);

% === Klimatologi ===
monthly_g = reshape(transport_g(1:12*n_years_g), 12, n_years_g);
monthly_e = reshape(transport_e(1:12*n_years_e), 12, n_years_e);
clim_g = mean(monthly_g, 2);
clim_e = mean(monthly_e, 2);

% === Plot ===
figure;
set(gcf, 'Position', get(0, 'Screensize'));
plot(1:12, clim_g, 'r-', 'LineWidth', 2); hold on;
plot(1:12, clim_e, 'b-', 'LineWidth', 2);
grid on; box on;

% Korelasi
R = corr(clim_g(:), clim_e(:), 'rows','complete');

% Mean Difference
MD = mean(clim_g - clim_e);

text(1, max([clim_g, clim_e],[],'all') - 0.2, ...
    sprintf('R = %.2f\n\\Delta = %.2f Sv', R, MD), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k');

xticks(1:12);
xticklabels({'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'});
% xlabel('Month');
ylabel('Meridional Transport (Sv)');
% title(['Monthly Climatology of Meridional Transport at ' num2str(target_lat) '\circN (' num2str(lon_min) '\circ–' num2str(lon_max) '\circ)']);
legend('GLORYS','ECCO');

% Simpan
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_Transport_M.png'), 'Resolution', 300);


% === Fungsi Hitung Transport Meridional ===
function [total_transport, time] = calc_meridional_transport(file, varname, lon_name, lat_name, depth_name, time_name)
    target_lat = 1.5;
    lon_min = 125.3;
    lon_max = 127.5;
    depth_max = 5;

    lon = ncread(file, lon_name);
    lat = ncread(file, lat_name);
    depth = ncread(file, depth_name);
    vo = ncread(file, varname);
    vo = permute(vo, [2 1 3 4]);
    time = ncread(file, time_name);

    [~, idx_lat] = min(abs(lat - target_lat));
    lon_idx = find(lon >= lon_min & lon <= lon_max);
    depth_mask = depth <= depth_max;

    % dx dalam meter
    dx = deg2km(abs(diff(lon(lon_idx)))) * 1000;
    dx = [dx; dx(end)];

    % dz dari layer tengah
    depth_relevant = depth(depth_mask);
    dz = zeros(size(depth_relevant));
    if ~isempty(depth_relevant)
        dz(1) = depth_relevant(1) + (depth_relevant(2) - depth_relevant(1))/2;
        if length(depth_relevant) == 1
            dz(1) = depth_max - depth_relevant(1);
        end
        for k = 2:length(depth_relevant)-1
            dz(k) = (depth_relevant(k+1) - depth_relevant(k-1))/2;
        end
        if length(depth_relevant) > 1
            dz(end) = (depth_relevant(end) - depth_relevant(end-1))/2 + (depth_max - depth_relevant(end));
        end
    else
        error('Tidak ada layer kedalaman yang relevan.');
    end

    [DX, DZ] = meshgrid(dx, dz);
    area = DX .* DZ;

    nTime = size(vo, 4);
    total_transport = nan(nTime, 1);

    for t = 1:nTime
        vo_section = squeeze(vo(idx_lat, lon_idx, depth_mask, t));
        vo_section = vo_section';
        transport = vo_section .* area;
        total_transport(t) = sum(transport(:), 'omitnan') / 1e6;
    end
end
