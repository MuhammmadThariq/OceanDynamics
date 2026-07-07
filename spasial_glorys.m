clc; clear; close all;

%% ================================================= INISIALISASI =================================================
dataFolder = 'C:\tomini';
outputFolder = 'C:\tomini\output';

fName = 'glorysTomini.nc';
ncdisp(fName);

% Longitude, Latitude, and Time
lonOce = ncread(fName,'longitude');
lonOce = lonOce';
latOce = ncread(fName,'latitude');
latOce = flipud(latOce);

[lonOce, latOce] = meshgrid(double(lonOce),double(latOce));
time = ncread(fName,'time');
time = datetime(1970,1,1) + seconds(time);

% Parameters 
sst = squeeze(ncread(fName,'thetao'));   % Temperature, °C
sst = flipud(permute(sst,[2 1 4 3]));
sal = squeeze(ncread(fName,'so'));   % Salinity, PSU
sal = flipud(permute(sal,[2 1 4 3]));
uo = squeeze(ncread(fName,'uo'));    % Zonal current, m/s
uo = flipud(permute(uo(:,:,1:length(time)),[2 1 4 3]));
vo = squeeze(ncread(fName,'vo'));    % Meridional current, m/s
vo = flipud(permute(vo(:,:,1:length(time)),[2 1 4 3]));

% %% ================================================= TELUK TOMINI =================================================
% 
% % Longitude, Latitude
% n = 2;
% s = -2;
% w = 119.5;
% e = 126;
% 
% % Buat mask area Teluk Tomini
% maskTomini = (lonOce >= w & lonOce <= e) & (latOce >= s & latOce <= n);
%    
% %% Sea Surface Temperature (SST)
% 
% % Hitung SST rata-rata bulanan
% sst_monthly_avg = zeros(size(sst,1), size(sst,2), 12);
% for month = 1:12
%     indices = month:12:120; 
%     sst_monthly_avg(:,:,month) = mean(sst(:,:,indices), 3, 'omitnan'); 
% end
% 
% % Inisialisasi array untuk menyimpan nilai min dan max sst bulanan
% minSST_tomini = zeros(1, 12);
% maxSST_tomini = zeros(1, 12);
% 
% for month = 1:12
%     sst_temp = sst_monthly_avg(:,:,month);
%     sst_masked = sst_temp(maskTomini);
%     minSST_tomini(month) = min(sst_masked, [], 'omitnan');
%     maxSST_tomini(month) = max(sst_masked, [], 'omitnan');
% end
% 
% % Nilai minimum dan maksimum keseluruhan hanya di area Tomini
% minSST = min(minSST_tomini);
% maxSST = max(maxSST_tomini);
% 
% % Hitung UV rata-rata bulanan
% uo_monthly_avg = zeros(size(uo,1), size(uo,2), 12);
% vo_monthly_avg = zeros(size(vo,1), size(vo,2), 12);
% for month = 1:12
%     indices = month:12:120;
%     uo_monthly_avg(:,:,month) = mean(uo(:,:,indices), 3, 'omitnan');
%     vo_monthly_avg(:,:,month) = mean(vo(:,:,indices), 3, 'omitnan');
% end
% 
% % Set figure dan colormap
% figure()
% set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
% 
% % Ambil colormap dari matplotlib
% cmap = getPyPlot_cMap('RdYlBu_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');
% 
% % Visualisasi
% for month = 1:12
%     subplot(3,4,month)
%     m_proj('miller','lon',[w e],'lat',[s n]);
%     m_pcolor(lonOce,latOce,sst_monthly_avg(:,:,month));
%     shading interp; hold on;
%     m_contourf(lonOce,latOce,sst_monthly_avg(:,:,month), (minSST:0.05:maxSST), 'edgeColor','none'); hold on;
%     m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
%     step = 4;
%     lon_sample = lonOce(1:step:end,1:step:end);
%     lat_sample = latOce(1:step:end,1:step:end);
%     u_sample = uo_monthly_avg(1:step:end,1:step:end,month);
%     v_sample = vo_monthly_avg(1:step:end,1:step:end,month);
%     m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1, 'k');
%     m_grid('linestyle','none','xtick',4,'ytick',4,'fontsize',9);
%     title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
%     caxis([minSST maxSST]);
%     colormap(cmap);
% end
% 
% % Colorbar terpisah di kanan
% h = colorbar('Position', [0.92 0.1 0.02 0.8]); % [left bottom width height]
% xlabel(h, 'Sea surface temperature ({\circ}C)', 'fontsize',12)
% 
% %Teks latitude longitude
% annotation('textbox', [0.45, 0.075, 0.1, 0.03], 'String', 'Longitude (°E)', ...
%     'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 12);
% annotation('textbox', [0.08, 0.45, 0.1, 0.1], 'String', 'Latitude (°N)', ...
%     'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
%     'Rotation', 90, 'FontSize', 12);
% 
% % Judul keseluruhan figure
% sgtitle('Monthly Average SST Teluk Tomini (2010-2019) GLORYS', 'fontsize',16, 'fontweight','bold');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'Tomini_SST_G.png'), 'Resolution', 300);
% 
% %% Salinity
% 
% % Hitung salinitas rata-rata bulanan
% sal_monthly_avg = zeros(size(sal,1), size(sal,2), 12);
% for month = 1:12
%     indices = month:12:120; 
%     sal_monthly_avg(:,:,month) = mean(sal(:,:,indices), 3, 'omitnan'); 
% end
% 
% % Inisialisasi array untuk menyimpan nilai min dan max salinitas bulanan
% minSal_tomini = zeros(1, 12);
% maxSal_tomini = zeros(1, 12);
% 
% for month = 1:12
%     sal_temp = sal_monthly_avg(:,:,month);
%     sal_masked = sal_temp(maskTomini);
%     minSal_tomini(month) = min(sal_masked, [], 'omitnan');
%     maxSal_tomini(month) = max(sal_masked, [], 'omitnan');
% end
% 
% % Nilai minimum dan maksimum keseluruhan hanya di area Tomini
% minSal = min(minSal_tomini);
% maxSal = max(maxSal_tomini);
% 
% % Set figure dan colormap
% figure()
% set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
% 
% % Ambil colormap dari matplotlib
% cmap = getPyPlot_cMap('RdYlBu_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');
% 
% % Visualisasi
% for month = 1:12
%     subplot(3,4,month)
%     m_proj('miller','lon',[w e],'lat',[s n]);
%     m_pcolor(lonOce,latOce,sal_monthly_avg(:,:,month));
%     shading interp; hold on;
%     m_contourf(lonOce,latOce,sal_monthly_avg(:,:,month), (minSal:0.05:maxSal), 'edgeColor','none'); hold on;
%     m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
%     step = 4;
%     lon_sample = lonOce(1:step:end,1:step:end);
%     lat_sample = latOce(1:step:end,1:step:end);
%     u_sample = uo_monthly_avg(1:step:end,1:step:end,month);
%     v_sample = vo_monthly_avg(1:step:end,1:step:end,month);
%     m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1, 'k');
%     m_grid('linestyle','none','xtick',4,'ytick',4,'fontsize',9);
%     title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
%     caxis([minSal maxSal]);
%     colormap(cmap);
% end
% 
% % Colorbar terpisah di kanan
% h = colorbar('Position', [0.92 0.1 0.02 0.8]); % [left bottom width height]
% xlabel(h, 'Salinity (PSU)', 'fontsize',12)
% 
% %Teks latitude longitude
% annotation('textbox', [0.45, 0.075, 0.1, 0.03], 'String', 'Longitude (°E)', ...
%     'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 12);
% annotation('textbox', [0.08, 0.45, 0.1, 0.1], 'String', 'Latitude (°N)', ...
%     'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
%     'Rotation', 90, 'FontSize', 12);
% 
% % Judul keseluruhan figure
% sgtitle('Monthly Average SSS Teluk Tomini (2010-2019) GLORYS', 'fontsize',16, 'fontweight','bold');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'Tomini_SSS_G.png'), 'Resolution', 300);
% 
% %% ================================================= LAUT MALUKU =================================================
% 
% % Longitude, Latitude
% n = 3;
% w = 123.6;
% s = -1.8;
% e = 127.8;
% 
% % Buat mask area Laut Maluku
% maskMaluku = (lonOce >= w & lonOce <= e) & (latOce >= s & latOce <= n);
% 
% %% Sea Surface Temperature (SST)
% 
% % Hitung SST rata-rata bulanan
% sst_monthly_avg = zeros(size(sst,1), size(sst,2), 12);
% for month = 1:12
%     indices = month:12:120; 
%     sst_monthly_avg(:,:,month) = mean(sst(:,:,indices), 3, 'omitnan'); 
% end
% 
% % Inisialisasi array untuk menyimpan nilai min dan max sst bulanan
% minSST_maluku = zeros(1, 12);
% maxSST_maluku = zeros(1, 12);
% 
% for month = 1:12
%     sst_temp = sst_monthly_avg(:,:,month);
%     sst_masked = sst_temp(maskMaluku);
%     minSST_maluku(month) = min(sst_masked, [], 'omitnan');
%     maxSST_maluku(month) = max(sst_masked, [], 'omitnan');
% end
% 
% % Nilai minimum dan maksimum keseluruhan hanya di area Maluku
% minSST = min(minSST_maluku);
% maxSST = max(maxSST_maluku);
% 
% % Hitung UV rata-rata bulanan
% uo_monthly_avg = zeros(size(uo,1), size(uo,2), 12);
% vo_monthly_avg = zeros(size(vo,1), size(vo,2), 12);
% for month = 1:12
%     indices = month:12:120;
%     uo_monthly_avg(:,:,month) = mean(uo(:,:,indices), 3, 'omitnan');
%     vo_monthly_avg(:,:,month) = mean(vo(:,:,indices), 3, 'omitnan');
% end
% 
% % Set figure dan colormap
% figure()
% set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
% 
% % Ambil colormap dari matplotlib
% cmap = getPyPlot_cMap('RdYlBu_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');
% 
% % Visualisasi
% for month = 1:12
%     subplot(3,4,month)
%     m_proj('miller','lon',[w e],'lat',[s n]);
%     m_pcolor(lonOce,latOce,sst_monthly_avg(:,:,month));
%     shading interp; hold on;
%     m_contourf(lonOce,latOce,sst_monthly_avg(:,:,month), (minSST:0.05:maxSST), 'edgeColor','none'); hold on;
%     m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
%     step = 4;
%     lon_sample = lonOce(1:step:end,1:step:end);
%     lat_sample = latOce(1:step:end,1:step:end);
%     u_sample = uo_monthly_avg(1:step:end,1:step:end,month);
%     v_sample = vo_monthly_avg(1:step:end,1:step:end,month);
%     m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1, 'k');
%     m_grid('linestyle','none','xtick',4,'ytick',6,'fontsize',9);
%     title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
%     caxis([minSST maxSST]);
%     colormap(cmap);
% end
% 
% % Colorbar terpisah di kanan
% h = colorbar('Position', [0.92 0.1 0.02 0.8]); % [left bottom width height]
% xlabel(h, 'Sea surface temperature ({\circ}C)', 'fontsize',12)
% 
% %Teks latitude longitude
% annotation('textbox', [0.45, 0.075, 0.1, 0.03], 'String', 'Longitude (°E)', 'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 12);
% annotation('textbox', [0.08, 0.45, 0.1, 0.1], 'String', 'Latitude (°N)', 'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'Rotation', 90, 'FontSize', 12);
% 
% % Judul keseluruhan figure
% sgtitle('Monthly Average SST Laut Maluku (2010-2019) GLORYS', 'fontsize',16, 'fontweight','bold');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'Maluku_SST_G.png'), 'Resolution', 300);
% 
% %% Salinity
% 
% % Hitung salinitas rata-rata bulanan seperti sebelumnya
% sal_monthly_avg = zeros(size(sal,1), size(sal,2), 12);
% for month = 1:12
%     indices = month:12:120; 
%     sal_monthly_avg(:,:,month) = mean(sal(:,:,indices), 3, 'omitnan'); 
% end
% 
% % Inisialisasi array untuk menyimpan nilai min dan max salinitas bulanan
% minSal_maluku = zeros(1, 12);
% maxSal_maluku = zeros(1, 12);
% 
% for month = 1:12
%     sal_temp = sal_monthly_avg(:,:,month);
%     sal_masked = sal_temp(maskMaluku);
%     minSal_maluku(month) = min(sal_masked, [], 'omitnan');
%     maxSal_maluku(month) = max(sal_masked, [], 'omitnan');
% end
% 
% % Nilai minimum dan maksimum keseluruhan hanya di area Maluku
% minSal = min(minSal_maluku);
% maxSal = max(maxSal_maluku);
% 
% % Set figure dan colormap
% figure()
% set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
% 
% % Ambil colormap dari matplotlib
% cmap = getPyPlot_cMap('RdYlBu_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');
% 
% % Visualisasi
% for month = 1:12
%     subplot(3,4,month)
%     m_proj('miller','lon',[w e],'lat',[s n]);
%     m_pcolor(lonOce,latOce,sal_monthly_avg(:,:,month));
%     shading interp; hold on;
%     m_contourf(lonOce,latOce,sal_monthly_avg(:,:,month), (minSal:0.05:maxSal), 'edgeColor','none'); hold on;
%     m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
%     step = 4;
%     lon_sample = lonOce(1:step:end,1:step:end);
%     lat_sample = latOce(1:step:end,1:step:end);
%     u_sample = uo_monthly_avg(1:step:end,1:step:end,month);
%     v_sample = vo_monthly_avg(1:step:end,1:step:end,month);
%     m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1, 'k');
%     m_grid('linestyle','none','xtick',4,'ytick',6,'fontsize',9);
%     title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
%     caxis([minSal maxSal]);
%     colormap(cmap);
% end
% 
% % Colorbar terpisah di kanan
% h = colorbar('Position', [0.92 0.1 0.02 0.8]); % [left bottom width height]
% xlabel(h, 'Salinity (PSU)', 'fontsize',12)
% 
% %Teks latitude longitude
% annotation('textbox', [0.45, 0.075, 0.1, 0.03], 'String', 'Longitude (°E)','EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 12);
% annotation('textbox', [0.08, 0.45, 0.1, 0.1], 'String', 'Latitude (°N)','EdgeColor', 'none', 'HorizontalAlignment', 'center', 'Rotation', 90, 'FontSize', 12);
% 
% % Judul keseluruhan figure
% sgtitle('Monthly Average SSS Laut Maluku (2010-2019) GLORYS', 'fontsize',16, 'fontweight','bold');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'Maluku_SSS_G.png'), 'Resolution', 300);

%% ================================================= TOMINI & MALUKU =================================================

% Longitude, Latitude
n = 3;
w = 119;
s = -2.5;
e = 128.5;

% Buat mask area Laut Maluku
maskMaluku = (lonOce >= w & lonOce <= e) & (latOce >= s & latOce <= n);

%% Sea Surface Temperature (SST)

% Hitung SST rata-rata bulanan
sst_monthly_avg = zeros(size(sst,1), size(sst,2), 12);
for month = 1:12
    indices = month:12:120; 
    sst_monthly_avg(:,:,month) = mean(sst(:,:,indices), 3, 'omitnan'); 
end

% Inisialisasi array untuk menyimpan nilai min dan max sst bulanan
minSST_maluku = zeros(1, 12);
maxSST_maluku = zeros(1, 12);

for month = 1:12
    sst_temp = sst_monthly_avg(:,:,month);
    sst_masked = sst_temp(maskMaluku);
    minSST_maluku(month) = min(sst_masked, [], 'omitnan');
    maxSST_maluku(month) = max(sst_masked, [], 'omitnan');
end

% Nilai minimum dan maksimum keseluruhan hanya di area Maluku
minSST = min(minSST_maluku);
maxSST = max(maxSST_maluku);

% Hitung UV rata-rata bulanan
uo_monthly_avg = zeros(size(uo,1), size(uo,2), 12);
vo_monthly_avg = zeros(size(vo,1), size(vo,2), 12);
for month = 1:12
    indices = month:12:120;
    uo_monthly_avg(:,:,month) = mean(uo(:,:,indices), 3, 'omitnan');
    vo_monthly_avg(:,:,month) = mean(vo(:,:,indices), 3, 'omitnan');
end

% Set figure dan colormap
figure('Color','w', 'Position', [100 100 1200 600]);
set(gcf, 'Position', get(0, 'Screensize'))
t = tiledlayout(3,4,'TileSpacing','compact', 'Padding','compact');
cmap = getPyPlot_cMap('RdYlBu_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');

step = 6;

% Visualisasi
for month = 1:12
    ax = nexttile;
    row = ceil(month / 4);
    col = mod(month-1, 4) + 1;
    show_lat = (col == 1);
    show_lon = (row == 3);

    m_proj('miller','lon',[w e],'lat',[s n]);
    m_pcolor(lonOce,latOce,sst_monthly_avg(:,:,month));
    shading interp; hold on;
    m_contourf(lonOce,latOce,sst_monthly_avg(:,:,month), (minSST:0.05:maxSST), 'edgeColor','none'); hold on;
    m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
    lon_sample = lonOce(1:step:end,1:step:end);
    lat_sample = latOce(1:step:end,1:step:end);
    u_sample = uo_monthly_avg(1:step:end,1:step:end,month);
    v_sample = vo_monthly_avg(1:step:end,1:step:end,month);
    m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1.3, 'k');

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

    title(datestr(datenum(2000,month,1),'mmmm'), 'fontsize',12, 'fontweight','bold');
    caxis([minSST maxSST]);
    colormap(cmap);
end

% Colorbar
cb = colorbar('eastoutside');
cb.Layout.Tile = 'east';
cb.Label.String = 'Sea surface temperature ({\circ}C)';
cb.Label.FontSize = 12;
cb.Label.Interpreter = 'tex';

% %Teks latitude longitude
% annotation('textbox', [0.45, 0.075, 0.1, 0.03], 'String', 'Longitude (°E)', 'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 12);
% annotation('textbox', [0.08, 0.45, 0.1, 0.1], 'String', 'Latitude (°N)', 'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'Rotation', 90, 'FontSize', 12);

% Judul keseluruhan figure
% sgtitle('Monthly Average SSTGLORYS', 'fontsize',16, 'fontweight','bold');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Full_SST_G.png'), 'Resolution', 300);

%% Salinity

% Hitung salinitas rata-rata bulanan seperti sebelumnya
sal_monthly_avg = zeros(size(sal,1), size(sal,2), 12);
for month = 1:12
    indices = month:12:120; 
    sal_monthly_avg(:,:,month) = mean(sal(:,:,indices), 3, 'omitnan'); 
end

% Inisialisasi array untuk menyimpan nilai min dan max salinitas bulanan
minSal_maluku = zeros(1, 12);
maxSal_maluku = zeros(1, 12);

for month = 1:12
    sal_temp = sal_monthly_avg(:,:,month);
    sal_masked = sal_temp(maskMaluku);
    minSal_maluku(month) = min(sal_masked, [], 'omitnan');
    maxSal_maluku(month) = max(sal_masked, [], 'omitnan');
end

% Nilai minimum dan maksimum keseluruhan hanya di area Maluku
minSal = min(minSal_maluku);
maxSal = max(maxSal_maluku);

% Set figure dan colormap
figure('Color','w', 'Position', [100 100 1200 600]);
set(gcf, 'Position', get(0, 'Screensize'));
t = tiledlayout(3,4,'TileSpacing','compact', 'Padding','compact');
cmap = getPyPlot_cMap('RdYlBu_r', [], [], '"C:\Users\Muhammad Thariq\AppData\Local\Programs\Python\Python310\python.exe"');

% Visualisasi
for month = 1:12
    ax = nexttile;
    row = ceil(month / 4);
    col = mod(month-1, 4) + 1;
    show_lat = (col == 1);
    show_lon = (row == 3);

    m_proj('miller','lon',[w e],'lat',[s n]);
    m_pcolor(lonOce,latOce,sal_monthly_avg(:,:,month));
    shading interp; hold on;
    m_contourf(lonOce,latOce,sal_monthly_avg(:,:,month), (minSal:0.05:maxSal), 'edgeColor','none'); hold on;
    m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
    lon_sample = lonOce(1:step:end,1:step:end);
    lat_sample = latOce(1:step:end,1:step:end);
    u_sample = uo_monthly_avg(1:step:end,1:step:end,month);
    v_sample = vo_monthly_avg(1:step:end,1:step:end,month);
    m_quiver(lon_sample, lat_sample, u_sample, v_sample, 1.3, 'k');
    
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
    caxis([32.94 maxSal]);
    colormap(cmap);
end

% Colorbar
cb = colorbar('eastoutside');
cb.Layout.Tile = 'east';
cb.Label.String = 'Salinity (PSU)';
cb.Label.FontSize = 12;
cb.Label.Interpreter = 'tex';

% %Teks latitude longitude
% annotation('textbox', [0.45, 0.075, 0.1, 0.03], 'String', 'Longitude (°E)','EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 12);
% annotation('textbox', [0.08, 0.45, 0.1, 0.1], 'String', 'Latitude (°N)','EdgeColor', 'none', 'HorizontalAlignment', 'center', 'Rotation', 90, 'FontSize', 12);

% % Judul keseluruhan figure
% sgtitle('Monthly Average SSS Tomini & Maluku (2010-2019) GLORYS', 'fontsize',16, 'fontweight','bold');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Full_SSS_G.png'), 'Resolution', 300);