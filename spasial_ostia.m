clc; clear; close all;

%% ================================================= INISIALISASI =================================================
dataFolder = 'C:\tomini';
outputFolder = 'C:\tomini\output';

fName_O = 'ostiaTomini.nc';
ncdisp(fName_O);

%% Convert time Ostia
% Load data time dan SST
time_ostia = ncread(fName_O, 'time');  % [3652x1]
sst_ostia = ncread(fName_O, 'analysed_sst');  % [235 x 182 x 3652]

time_dt = datetime(1970,1,1) + seconds(time_ostia);

% Ambil tahun & bulan
years = year(time_dt);
months = month(time_dt);

% Buat penanda waktu bulanan unik
[~,~,month_group] = unique(datenum(years, months, 1));  % grup bulan unik

% Inisialisasi array hasil
sst_monthly_O = NaN(size(sst_ostia,1), size(sst_ostia,2), max(month_group));

% Hitung rata-rata per bulan
for i = 1:max(month_group)
    idx = find(month_group == i);  % indeks untuk bulan ke-i
    sst_monthly_O(:,:,i) = mean(sst_ostia(:,:,idx), 3, 'omitnan');
end

% Longitude, Latitude, and Time
lonOce = ncread(fName_O,'longitude');
lonOce = lonOce';
latOce = ncread(fName_O,'latitude');
latOce = flipud(latOce);

[lonOce, latOce] = meshgrid(double(lonOce),double(latOce));

% Parameters 
sst_O = squeeze(sst_monthly_O);   % Temperature, K
sst_O = flipud(permute(sst_O,[2 1 3]));
sst_O = sst_O - 273.15; % Temperature, C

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
% sst_monthly_avg_O = zeros(size(sst_O,1), size(sst_O,2), 12);
% for month = 1:12
%     indices = month:12:120; 
%     sst_monthly_avg_O(:,:,month) = mean(sst_O(:,:,indices), 3, 'omitnan'); 
% end
% 
% % Inisialisasi array untuk menyimpan nilai min dan max sst bulanan
% minSST_tomini_O = zeros(1, 12);
% maxSST_tomini_O = zeros(1, 12);
% 
% for month = 1:12
%     sst_temp_O = sst_monthly_avg_O(:,:,month);
%     sst_masked_O = sst_temp_O(maskTomini);
%     minSST_tomini_O(month) = min(sst_masked_O, [], 'omitnan');
%     maxSST_tomini_O(month) = max(sst_masked_O, [], 'omitnan');
% end
% 
% % Nilai minimum dan maksimum keseluruhan hanya di area Tomini
% minSST_O = min(minSST_tomini_O);
% maxSST_O = max(maxSST_tomini_O);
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
%     m_pcolor(lonOce,latOce,sst_monthly_avg_O(:,:,month));
%     shading interp; hold on;
%     m_contourf(lonOce,latOce,sst_monthly_avg_O(:,:,month), (minSST_O:0.05:maxSST_O), 'edgeColor','none'); hold on;
%     m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
%     m_grid('linestyle','none','xtick',4,'ytick',4,'fontsize',9);
%     title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
%     caxis([minSST_O maxSST_O]);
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
% sgtitle('Monthly Average SST Teluk Tomini (2010-2019) OSTIA', 'fontsize',16, 'fontweight','bold');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'Tomini_SST_O.png'), 'Resolution', 300);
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
% sst_monthly_avg_O = zeros(size(sst_O,1), size(sst_O,2), 12);
% for month = 1:12
%     indices = month:12:120; 
%     sst_monthly_avg_O(:,:,month) = mean(sst_O(:,:,indices), 3, 'omitnan'); 
% end
% 
% % Inisialisasi array untuk menyimpan nilai min dan max sst bulanan
% minSST_maluku_O = zeros(1, 12);
% maxSST_maluku_O = zeros(1, 12);
% 
% for month = 1:12
%     sst_temp_O = sst_monthly_avg_O(:,:,month);
%     sst_masked_O = sst_temp_O(maskMaluku);
%     minSST_maluku_O(month) = min(sst_masked_O, [], 'omitnan');
%     maxSST_maluku_O(month) = max(sst_masked_O, [], 'omitnan');
% end
% 
% % Nilai minimum dan maksimum keseluruhan hanya di area Maluku
% minSST_O = min(minSST_maluku_O);
% maxSST_O = max(maxSST_maluku_O);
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
%     m_pcolor(lonOce,latOce,sst_monthly_avg_O(:,:,month));
%     shading interp; hold on;
%     m_contourf(lonOce,latOce,sst_monthly_avg_O(:,:,month), (minSST_O:0.05:maxSST_O), 'edgeColor','none'); hold on;
%     m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
%     m_grid('linestyle','none','xtick',4,'ytick',6,'fontsize',9);
%     title(datestr(datenum(2000,month,1),'mmmm'),'fontsize',12,'fontweight','bold');
%     caxis([minSST_O maxSST_O]);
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
% sgtitle('Monthly Average SST Laut Maluku (2010-2019) OSTIA', 'fontsize',16, 'fontweight','bold');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'Maluku_SST_O.png'), 'Resolution', 300);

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
sst_monthly_avg_O = zeros(size(sst_O,1), size(sst_O,2), 12);
for month = 1:12
    indices = month:12:120; 
    sst_monthly_avg_O(:,:,month) = mean(sst_O(:,:,indices), 3, 'omitnan'); 
end

% Inisialisasi array untuk menyimpan nilai min dan max sst bulanan
minSST_maluku_O = zeros(1, 12);
maxSST_maluku_O = zeros(1, 12);

for month = 1:12
    sst_temp_O = sst_monthly_avg_O(:,:,month);
    sst_masked_O = sst_temp_O(maskMaluku);
    minSST_maluku_O(month) = min(sst_masked_O, [], 'omitnan');
    maxSST_maluku_O(month) = max(sst_masked_O, [], 'omitnan');
end

% Nilai minimum dan maksimum keseluruhan hanya di area Maluku
minSST_O = min(minSST_maluku_O);
maxSST_O = max(maxSST_maluku_O);

% Set figure dan colormap
figure('Color','w', 'Position', [100 100 1200 600]);
set(gcf, 'Position', get(0, 'Screensize'))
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
    m_pcolor(lonOce,latOce,sst_monthly_avg_O(:,:,month));
    shading interp; hold on;
    m_contourf(lonOce,latOce,sst_monthly_avg_O(:,:,month), (minSST_O:0.05:maxSST_O), 'edgeColor','none'); hold on;
    m_gshhs_l('patch',[.8 .8 .8],'edgeColor',[.2 .2 .2],'linewidth',.5);
    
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
    caxis([minSST_O maxSST_O]);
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
% 
% % Judul keseluruhan figure
% sgtitle('Monthly Average SST Tomini & Maluku (2010-2019) OSTIA', 'fontsize',16, 'fontweight','bold');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'Full_SST_O.png'), 'Resolution', 300);

