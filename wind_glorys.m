clc; clear;

%% ========================= LOAD DATA WIND CMEMS =========================
outputFolder = 'C:\tomini\output';
file = 'glorysWind.nc';
ncdisp(file);
asdads
lonWind = ncread(file, 'longitude'); % [48x1]
latWind = ncread(file, 'latitude');  % [40x1]
timeWind = ncread(file, 'time');
timeWind = datetime(1970,1,1) + seconds(timeWind);

eastward_wind = ncread(file, 'eastward_wind');   % [lon x lat x time]
northward_wind = ncread(file, 'northward_wind');

% Transpose dimensi agar sesuai meshgrid (lat di baris, lon di kolom)
eastward_wind = permute(eastward_wind, [2, 1, 3]);    % [lat x lon x time]
northward_wind = permute(northward_wind, [2, 1, 3]);

% Buat grid lon-lat
[lonGrid, latGrid] = meshgrid(double(lonWind), double(latWind));

% Batas wilayah (Teluk Tomini)
nFull = 3;
wFull = 119;
sFull = -2.5;
eFull = 128.5;

%% ========================= VISUALISASI QUVER WIND =========================

figure('Color','w', 'Position', [100 100 1200 600]);
set(gcf, 'Position', get(0, 'Screensize'))
t = tiledlayout(3,4,'TileSpacing','compact', 'Padding','compact');

for month = 1:12
    ax = nexttile;
    row = ceil(month / 4);
    col = mod(month-1, 4) + 1;
    show_lat = (col == 1);
    show_lon = (row == 3);
    
    m_proj('miller','lon',[wFull eFull],'lat',[sFull nFull]);

    % Sampling data
    step = 2;
    u = eastward_wind(:,:,month);
    v = northward_wind(:,:,month);
    u_sample = u(1:step:end, 1:step:end);
    v_sample = v(1:step:end, 1:step:end);
    lon_sample = lonGrid(1:step:end, 1:step:end);
    lat_sample = latGrid(1:step:end, 1:step:end);

    % Hitung magnitude
    mag = sqrt(u.^2 + v.^2);
    hold on
    m_pcolor(lonGrid, latGrid, mag); 
    shading interp;
    m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1, 'k');
    m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.3 .3 .3],'linewidth',0.5);
    
    if show_lon && show_lat
        m_grid('linestyle','none','xtick',5,'ytick',6,'fontsize',8, ...
            'tickdir','out', ...
            'xlabeldir','middle', ... 
            'ylabeldir','end');
    elseif show_lon
        m_grid('linestyle','none','xtick',5,'ytick',[], 'fontsize',8, ...
            'tickdir','out', ...
            'xlabeldir','middle');
    elseif show_lat
        m_grid('linestyle','none','xtick',[], 'ytick',6, 'fontsize',8, ...
            'tickdir','out', ...
            'ylabeldir','end');
    else
        m_grid('linestyle','none','xtick',[], 'ytick',[], 'fontsize',8, ...
            'tickdir','none');
    end

    title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
end

% Colorbar
cb = colorbar('eastoutside');
cb.Layout.Tile = 'east';
cb.Label.String = 'Wind speed (m/s)';
cb.Label.FontSize = 12;
cb.Label.Interpreter = 'tex';

% % Judul keseluruhan figure
% sgtitle('Rata-rata Bulanan Vektor Angin (10 m) Teluk Tomini - CMEMS', ...
%         'fontsize',16, 'fontweight','bold');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Wind_Tomini.png'), 'Resolution', 300);