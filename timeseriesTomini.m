clc; clear; close all;

%% ================================================= INISIALISASI =================================================
dataFolder = 'C:\tomini';
outputFolder = 'C:\tomini\output';

fName_g = 'glorysTomini.nc';
fName_o = 'ostiaTomini.nc';
fName_e = 'eccoTomini.nc';
fName_m = 'multiobsTomini.nc';
ncdisp(fName_g);
ncdisp(fName_o);
ncdisp(fName_e);
ncdisp(fName_m);

%% Convert time Ostia
% Load data time dan SST
time_ostia = ncread(fName_o, 'time');  % [3652x1]
sst_ostia = ncread(fName_o, 'analysed_sst');  % [235 x 182 x 3652]

% Konversi waktu ke datetime
time_dt = datetime(1970,1,1) + seconds(time_ostia);  % kalender gregorian

% Ambil tahun & bulan
years = year(time_dt);
months = month(time_dt);

% Buat penanda waktu bulanan unik
[~,~,month_group] = unique(datenum(years, months, 1));  % grup bulan unik

% Inisialisasi array hasil
sst_monthly_o = NaN(size(sst_ostia,1), size(sst_ostia,2), max(month_group));

% Hitung rata-rata per bulan
for i = 1:max(month_group)
    idx = find(month_group == i);  % indeks untuk bulan ke-i
    sst_monthly_o(:,:,i) = mean(sst_ostia(:,:,idx), 3, 'omitnan');
end

% Longitude, Latitude, and Time
lonOce = ncread(fName_g,'longitude');
lonOce = lonOce';
latOce = ncread(fName_g,'latitude');
latOce = flipud(latOce);
lonOce_e = ncread(fName_e,'longitude');
lonOce_e = lonOce_e';
latOce_e = ncread(fName_e,'latitude');
latOce_e = flipud(latOce_e);
lonOce_m = ncread(fName_m,'longitude');
lonOce_m = lonOce_m';
latOce_m = ncread(fName_m,'latitude');
latOce_m = flipud(latOce_m);

time = ncread(fName_g,'time');
time = datetime(1970,1,1) + seconds(time);
time_e = ncread(fName_e,'time');
time_e = datetime(1992,1,1) + hours(time_e);

% Parameters 
sst_g = squeeze(ncread(fName_g,'thetao'));   % Temperature, °C
sst_g = flipud(permute(sst_g,[2 1 4 3]));
sal_g = squeeze(ncread(fName_g,'so'));   % Salinity, PSU
sal_g = flipud(permute(sal_g,[2 1 4 3]));

sst_o = squeeze(sst_monthly_o);   % Temperature, °C
sst_o = flipud(permute(sst_o,[2 1 4 3]));
sst_o = sst_o - 273.15; % Temperature, C

sst_e = squeeze(ncread(fName_e,'THETA'));   % Temperature, °C
sst_e = flipud(permute(sst_e,[2 1 4 3]));
sal_e = squeeze(ncread(fName_e,'SALT'));   % Salinity, PSU
sal_e = flipud(permute(sal_e,[2 1 4 3]));

sal_m = squeeze(ncread(fName_m,'sos'));   % Salinity, PSU
sal_m = flipud(permute(sal_m,[2 1 4 3]));

%{
===================================================================================================================
                                                MASK REGION
===================================================================================================================
%}

% Longitude, Latitude
n1 = 2;
s1 = -2;
w1 = 119.5;
e1 = 126;

% Buat mask area Teluk Tomini
maskTomini = (lonOce >= w1 & lonOce <= e1) & (latOce >= s1 & latOce <= n1);
maskTomini_e = (lonOce_e >= w1 & lonOce_e <= e1) & (latOce_e >= s1 & latOce_e <= n1);
maskTomini_m = (lonOce_m >= w1 & lonOce_m <= e1) & (latOce_m >= s1 & latOce_m <= n1);

% Longitude, Latitude
n2 = 3;
w2 = 123.6;
s2 = -1.8;
e2 = 127.8;

% Buat mask area Laut Maluku
maskMaluku = (lonOce >= w2 & lonOce <= e2) & (latOce >= s2 & latOce <= n2);
maskMaluku_e = (lonOce_e >= w2 & lonOce_e <= e2) & (latOce_e >= s2 & latOce_e <= n2);
maskMaluku_m = (lonOce_m >= w2 & lonOce_m <= e2) & (latOce_m >= s2 & latOce_m <= n2);

%{
===================================================================================================================
                                                GRAFIK PERBANDINGAN TIME SERIES
===================================================================================================================
%}





% Inisialisasi array time series
sst_tomini_timeseries_g = zeros(1, length(time));
sal_tomini_timeseries_g = zeros(1, length(time));
sst_maluku_timeseries_g = zeros(1, length(time));
sal_maluku_timeseries_g = zeros(1, length(time));
sst_tomini_timeseries_o = zeros(1, length(time));
sst_maluku_timeseries_o = zeros(1, length(time));
sst_tomini_timeseries_e = zeros(1, length(time_e));
sal_tomini_timeseries_e = zeros(1, length(time_e));
sst_maluku_timeseries_e = zeros(1, length(time_e));
sal_maluku_timeseries_e = zeros(1, length(time_e));
sal_tomini_timeseries_m = zeros(1, length(time));
sal_maluku_timeseries_m = zeros(1, length(time));

% Loop untuk menghitung rata-rata tiap bulan
for t = 1:length(time)
    % Tomini
    sst_temp_g = sst_g(:,:,t);
    sal_temp_g = sal_g(:,:,t);
    sst_tomini_timeseries_g(t) = mean(sst_temp_g(maskTomini), 'omitnan');
    sal_tomini_timeseries_g(t) = mean(sal_temp_g(maskTomini), 'omitnan');
    sst_temp_o = sst_o(:,:,t);
    sst_tomini_timeseries_o(t) = mean(sst_temp_o(maskTomini), 'omitnan');
    sal_temp_m = sal_m(:,:,t);
    sal_tomini_timeseries_m(t) = mean(sal_temp_m(maskTomini_m), 'omitnan');
   
    % Maluku
    sst_temp_g = sst_g(:,:,t);
    sal_temp_g = sal_g(:,:,t);
    sst_maluku_timeseries_g(t) = mean(sst_temp_g(maskMaluku), 'omitnan');
    sal_maluku_timeseries_g(t) = mean(sal_temp_g(maskMaluku), 'omitnan');
    sst_temp_o = sst_o(:,:,t);
    sst_maluku_timeseries_o(t) = mean(sst_temp_o(maskMaluku), 'omitnan');
    sal_temp_m = sal_m(:,:,t);
    sal_maluku_timeseries_m(t) = mean(sal_temp_m(maskMaluku_m), 'omitnan');

end

for t = 1:length(time_e)
    % Tomini
    sst_temp_e = sst_e(:,:,t);
    sal_temp_e = sal_e(:,:,t);
    sst_tomini_timeseries_e(t) = mean(sst_temp_e(maskTomini_e), 'omitnan');
    sal_tomini_timeseries_e(t) = mean(sal_temp_e(maskTomini_e), 'omitnan');

    % Maluku
    sst_temp_e = sst_e(:,:,t);
    sal_temp_e = sal_e(:,:,t);
    sst_maluku_timeseries_e(t) = mean(sst_temp_e(maskMaluku_e), 'omitnan');
    sal_maluku_timeseries_e(t) = mean(sal_temp_e(maskMaluku_e), 'omitnan');
end


%% Plot grafik time series SST TOMINI

% Sinkronisasi OSTIA dengan waktu ECCO (2010–2017)
% Ambil indeks OSTIA dengan tahun <= 2017
idx_ecco = year(time) <= 2017;
sst_ostia_sync = sst_tomini_timeseries_o(idx_ecco);
sst_ecco_sync = sst_tomini_timeseries_e(1:length(sst_ostia_sync));

figure;
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
plot(time, sst_tomini_timeseries_o, 'g', 'LineWidth', 1.5); hold on;
plot(time, sst_tomini_timeseries_g, 'r', 'LineWidth', 1.5); hold on;
plot(time_e, sst_tomini_timeseries_e, 'b', 'LineWidth', 1.5); hold on;
% xlabel('Time');
ylabel('Sea Surface Temperature (°C)');
% title('Time Series SST Teluk Tomini');
legend('OSTIA_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');
grid on;

% Korelasi SST
R12_sst = corr(sst_tomini_timeseries_o(:), sst_tomini_timeseries_g(:), 'rows','complete');
R13_sst = corr(sst_ostia_sync(:), sst_ecco_sync(:), 'rows','complete');

% Mean Difference SST
mean_diff_og = mean(sst_tomini_timeseries_o - sst_tomini_timeseries_g); % OSTIA - GLORYS
mean_diff_oe = mean(sst_ostia_sync - sst_ecco_sync); % OSTIA - ECCO

text(1, min([sst_tomini_timeseries_o, sst_tomini_timeseries_g, sst_tomini_timeseries_e],[],'all') + 0.15, ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f °C\n\\Delta_{13} = %.2f °C'], ...
            R12_sst, R13_sst, mean_diff_og, mean_diff_oe), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

set(gca,'FontSize',12);
datetick('x','yyyy','keeplimits');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'TS1.png'), 'Resolution', 300);

% Plot grafik time series SST MALUKU

% Sinkronisasi OSTIA dengan waktu ECCO (2010–2017)
% Ambil indeks OSTIA dengan tahun <= 2017
idx_ecco = year(time) <= 2017;
sst_ostia_sync = sst_maluku_timeseries_o(idx_ecco);
sst_ecco_sync = sst_maluku_timeseries_e(1:length(sst_ostia_sync));

figure;
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

plot(time, sst_maluku_timeseries_o, 'g', 'LineWidth', 1.5); hold on;
plot(time, sst_maluku_timeseries_g, 'r', 'LineWidth', 1.5); hold on;
plot(time_e, sst_maluku_timeseries_e, 'b', 'LineWidth', 1.5); hold on;
% xlabel('Time');
ylabel('Sea Surface Temperature (°C)');
% title('Time Series SST Laut Maluku');
legend('OSTIA_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');
grid on;

%Korelasi SST
R12_sst = corr(sst_maluku_timeseries_o(:), sst_maluku_timeseries_g(:), 'rows','complete');
R13_sst = corr(sst_ostia_sync(:), sst_ecco_sync(:), 'rows','complete');

% Mean Difference SST
mean_diff_og = mean(sst_maluku_timeseries_o - sst_maluku_timeseries_g); % OSTIA - GLORYS
mean_diff_oe = mean(sst_ostia_sync - sst_ecco_sync); % OSTIA - ECCO

text(1, min([sst_maluku_timeseries_o, sst_maluku_timeseries_g, sst_maluku_timeseries_e],[],'all'), ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f °C\n\\Delta_{13} = %.2f °C'], ...
            R12_sst, R13_sst, mean_diff_og, mean_diff_oe), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

set(gca,'FontSize',12);
datetick('x','yyyy','keeplimits');

% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'TS2.png'), 'Resolution', 300);

%% Plot grafik time series Salinity TOMINI

% Sinkronisasi OSTIA dengan waktu ECCO (2010–2017)
% Ambil indeks OSTIA dengan tahun <= 2017
idx_ecco = year(time) <= 2017;
sal_multi_sync = sal_tomini_timeseries_m(idx_ecco);
sal_ecco_sync = sal_tomini_timeseries_e(1:length(sal_multi_sync));

figure;
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

plot(time, sal_tomini_timeseries_m, 'g', 'LineWidth', 1.5); hold on;
plot(time, sal_tomini_timeseries_g, 'r', 'LineWidth', 1.5); hold on;
plot(time_e, sal_tomini_timeseries_e, 'b', 'LineWidth', 1.5); hold on;
% xlabel('Time');
ylabel('Salinity (PSU)');
% title('Time Series Salinity Teluk Tomini');
legend('MULTIOBS_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');
grid on;

% Korelasi SSS 
R12_sal = corr(sal_tomini_timeseries_m(:), sal_tomini_timeseries_g(:), 'rows','complete');
R13_sal = corr(sal_multi_sync(:), sal_ecco_sync(:), 'rows','complete');

% Mean Difference SSS
mean_diff_sal_mg = mean(sal_tomini_timeseries_m - sal_tomini_timeseries_g);
mean_diff_sal_me = mean(sal_multi_sync - sal_ecco_sync);

text(1, max([sal_tomini_timeseries_m, sal_tomini_timeseries_g, sal_tomini_timeseries_e],[],'all') - 0.15, ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f PSU\n\\Delta_{13} = %.2f PSU'], ...
            R12_sal, R13_sal, mean_diff_sal_mg, mean_diff_sal_me), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

set(gca,'FontSize',12);
datetick('x','yyyy','keeplimits');
% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'TS3.png'), 'Resolution', 300);

% Plot grafik time series Salinity MALUKU

% Sinkronisasi OSTIA dengan waktu ECCO (2010–2017)
% Ambil indeks OSTIA dengan tahun <= 2017
idx_ecco = year(time) <= 2017;
sal_multi_sync = sal_maluku_timeseries_m(idx_ecco);
sal_ecco_sync = sal_maluku_timeseries_e(1:length(sal_multi_sync));

figure;
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen

plot(time, sal_maluku_timeseries_m, 'g', 'LineWidth', 1.5); hold on;
plot(time, sal_maluku_timeseries_g, 'r', 'LineWidth', 1.5); hold on;
plot(time_e, sal_maluku_timeseries_e, 'b', 'LineWidth', 1.5); hold on;
% xlabel('Time');
ylabel('Salinity (PSU)');
% title('Time Series Salinity Laut Maluku');
legend('MULTIOBS_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');
grid on;

% Korelasi SSS 
R12_sal = corr(sal_maluku_timeseries_m(:), sal_maluku_timeseries_g(:), 'rows','complete');
R13_sal = corr(sal_multi_sync(:), sal_ecco_sync(:), 'rows','complete');

% Mean Difference SSS
mean_diff_sal_mg = mean(sal_maluku_timeseries_m - sal_maluku_timeseries_g);
mean_diff_sal_me = mean(sal_multi_sync - sal_ecco_sync);

text(1, max([sal_maluku_timeseries_m, sal_maluku_timeseries_g, sal_maluku_timeseries_e],[],'all') + 0.13, ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f PSU\n\\Delta_{13} = %.2f PSU'], ...
            R12_sal, R13_sal, mean_diff_sal_mg, mean_diff_sal_me), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

set(gca,'FontSize',12);
datetick('x','yyyy','keeplimits');
% Simpan gambar
exportgraphics(gcf, fullfile(outputFolder, 'TS4.png'), 'Resolution', 300);
