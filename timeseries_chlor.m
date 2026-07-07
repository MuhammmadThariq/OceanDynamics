% ===================================================================
%  Time Series Chlorophyll-a (mg m^-3) - Subset Area: Teluk Tomini
% ===================================================================
clc; clear;

%% Load data dari NetCDF
file = 'C:\tomini\chlorOC.nc';
outputFolder = 'C:\tomini\output';
lat = ncread(file, 'latitude');         % [240 x 1]
lon = ncread(file, 'longitude');        % [288 x 1]
time = ncread(file, 'time');            % [120 x 1]
chl = ncread(file, 'CHL');              % [288 x 240 x 120]

% Reformat CHL menjadi [lat x lon x time]
chl = permute(chl, [2 1 3]);            % [240 x 288 x 120]

% Bersihkan nilai ekstrim
chl(chl < 0 | chl > 100) = NaN;

%% ================================================= TELUK TOMINI =================================================
%% Batas subset area
n = 2;
s = -2;
w = 119.5;
e = 126;

% Temukan indeks lat dan lon dalam batas
lat_idx = find(lat >= s & lat <= n);
lon_idx = find(lon >= w & lon <= e);

% Subset data
lat_sub = lat(lat_idx);
lon_sub = lon(lon_idx);
chl_sub = chl(lat_idx, lon_idx, :);   % [lat x lon x time]

%% Konversi waktu ke datetime
t0 = datetime(1970,1,1);
time_dt = t0 + seconds(time);   % 120 timestep bulanan

%% Hitung time series rata-rata spasial untuk setiap timestep
nTime = length(time);
chl_ts = nan(nTime,1);

for t = 1:nTime
    chl_ts(t) = mean(chl_sub(:,:,t), 'all', 'omitnan');
end

%% Plot Time Series
figure('Color','w','Position',[100 100 800 400]);
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

plot(time_dt, chl_ts,'LineWidth',1.5,'MarkerFaceColor','b');
% xlabel('Year','FontSize',12);
ylabel('Chlorophyll-a (mg m^{-3})','FontSize',12);
% title('Time Series Chlorophyll-a (2010–2019) – Teluk Tomini','FontSize',14);
grid on;

xlim([datetime(2010,1,1) datetime(2019,12,31)]);
xticks(datetime(2010,1,1):calyears(1):datetime(2019,1,1));
datetick('x','yyyy','keepticks');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'TS_Chlor_Tomini.png'), 'Resolution', 300);

%% ================================================= LAUT MALUKU =================================================
%% Batas subset area
n = 3;
w = 123.6;
s = -1.8;
e = 127.8;

% Temukan indeks lat dan lon dalam batas
lat_idx = find(lat >= s & lat <= n);
lon_idx = find(lon >= w & lon <= e);

% Subset data
lat_sub = lat(lat_idx);
lon_sub = lon(lon_idx);
chl_sub = chl(lat_idx, lon_idx, :);   % [lat x lon x time]

%% Konversi waktu ke datetime
t0 = datetime(1970,1,1);
time_dt = t0 + seconds(time);   % 120 timestep bulanan

%% Hitung time series rata-rata spasial untuk setiap timestep
nTime = length(time);
chl_ts = nan(nTime,1);

for t = 1:nTime
    chl_ts(t) = mean(chl_sub(:,:,t), 'all', 'omitnan');
end

%% Plot Time Series
figure('Color','w','Position',[100 100 800 400]);
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

plot(time_dt, chl_ts,'LineWidth',1.5,'MarkerFaceColor','b');
% xlabel('Year','FontSize',12);
ylabel('Chlorophyll-a (mg m^{-3})','FontSize',12);
% title('Time Series Chlorophyll-a (2010–2019) – Laut Maluku','FontSize',14);
grid on;

xlim([datetime(2010,1,1) datetime(2019,12,31)]);
xticks(datetime(2010,1,1):calyears(1):datetime(2019,1,1));
datetick('x','yyyy','keepticks');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'TS_Chlor_Maluku.png'), 'Resolution', 300);

% %% ================================================= TOMINI & MALUKU =================================================
% %% Batas subset area
% n = 3;       % batas utara
% w = 119;     % batas barat
% s = -2.5;    % batas selatan
% e = 128.5;   % batas timur
% 
% % Temukan indeks lat dan lon dalam batas
% lat_idx = find(lat >= s & lat <= n);
% lon_idx = find(lon >= w & lon <= e);
% 
% % Subset data
% lat_sub = lat(lat_idx);
% lon_sub = lon(lon_idx);
% chl_sub = chl(lat_idx, lon_idx, :);   % [lat x lon x time]
% 
% %% Konversi waktu ke datetime
% t0 = datetime(1970,1,1);
% time_dt = t0 + seconds(time);   % 120 timestep bulanan
% 
% %% Hitung time series rata-rata spasial untuk setiap timestep
% nTime = length(time);
% chl_ts = nan(nTime,1);
% 
% for t = 1:nTime
%     chl_ts(t) = mean(chl_sub(:,:,t), 'all', 'omitnan');
% end
% 
% %% Plot Time Series
% figure('Color','w','Position',[100 100 800 400]);
% set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
% 
% plot(time_dt, chl_ts,'LineWidth',1.5,'MarkerFaceColor','b');
% xlabel('Year','FontSize',12);
% ylabel('Chlorophyll-a (mg m^{-3})','FontSize',12);
% % title('Time Series Chlorophyll-a (2010–2019) – Tomini & Maluku','FontSize',14);
% grid on;
% 
% xlim([datetime(2010,1,1) datetime(2019,12,31)]);
% xticks(datetime(2010,1,1):calyears(1):datetime(2019,1,1));
% datetick('x','yyyy','keepticks');
% 
% % Simpan gambar
% exportgraphics(gcf, fullfile(outputFolder, 'TS_Chlor_Full.png'), 'Resolution', 300);