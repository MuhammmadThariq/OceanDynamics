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

sst_o = squeeze(sst_monthly_o);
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
                                                GRAFIK KLIMATOLOGI
===================================================================================================================
%}

%% ================================================= TOMINI =================================================

%% GLORYS

%SST
sst_climatology_g = zeros(1, 12); % To store the average SST for each month

for month = 1:12
    monthly_indices_g = month:12:length(time);

    % Extract SST data for the current month across all years
    sst_data_for_month_g = sst_g(:,:,monthly_indices_g);
    
    % Apply the spatial mask for Teluk Tomini to each time slice
    sst_masked_for_month_g = sst_data_for_month_g(repmat(maskTomini, [1 1 size(sst_data_for_month_g, 3)]));
    
    % Calculate the mean SST for the current month within the masked area, over all years
    sst_climatology_g(month) = mean(sst_masked_for_month_g, 'omitnan');
end

%SSS
sal_climatology_g = zeros(1, 12); % To store the average Salinity for each month

for month = 1:12
    monthly_indices_g = month:12:length(time);

    sal_data_for_month_g = sal_g(:,:,monthly_indices_g);
    sal_masked_for_month_g = sal_data_for_month_g(repmat(maskTomini, [1 1 size(sal_data_for_month_g, 3)]));
    
    sal_climatology_g(month) = mean(sal_masked_for_month_g, 'omitnan');
end

%% OSTIA

%SST
sst_climatology_o = zeros(1, 12); % To store the average SST for each month

for month = 1:12
    monthly_indices_o = month:12:length(time);
    sst_data_for_month_o = sst_o(:,:,monthly_indices_o);
    sst_masked_for_month_o = sst_data_for_month_o(repmat(maskTomini, [1 1 size(sst_data_for_month_o, 3)]));    
    sst_climatology_o(month) = mean(sst_masked_for_month_o, 'omitnan');
end

%% MULTIOBS
%SSS
sal_climatology_m = zeros(1, 12); % To store the average Salinity for each month

for month = 1:12
    monthly_indices_m = month:12:length(time);

    sal_data_for_month_m = sal_m(:,:,monthly_indices_m);
    sal_masked_for_month_m = sal_data_for_month_m(repmat(maskTomini_m, [1 1 size(sal_data_for_month_m, 3)]));
    
    sal_climatology_m(month) = mean(sal_masked_for_month_m, 'omitnan');
end

%% ECCO

%SST
sst_climatology_e = zeros(1, 12); % To store the average SST for each month

for month = 1:12
    monthly_indices_e = month:12:length(time_e);
    sst_data_for_month_e = sst_e(:,:,monthly_indices_e);
    sst_masked_for_month_e = sst_data_for_month_e(repmat(maskTomini_e, [1 1 size(sst_data_for_month_e, 3)]));    
    sst_climatology_e(month) = mean(sst_masked_for_month_e, 'omitnan');
end

%SSS
sal_climatology_e = zeros(1, 12); % To store the average Salinity for each month

for month = 1:12
    monthly_indices_e = month:12:length(time);

    sal_data_for_month_e = sal_e(:,:,monthly_indices_e);
    sal_masked_for_month_e = sal_data_for_month_e(repmat(maskTomini_e, [1 1 size(sal_data_for_month_e, 3)]));
    
    sal_climatology_e(month) = mean(sal_masked_for_month_e, 'omitnan');
end

%% ==================== Create the climatology plot for SST
figure();
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
plot(1:12, sst_climatology_o, 'g', 'LineWidth', 1.5); hold on;
plot(1:12, sst_climatology_g, 'r', 'LineWidth', 1.5); hold on;
plot(1:12, sst_climatology_e, 'b', 'LineWidth', 1.5); hold on;

grid on;
box on;
set(gca, 'XTick', 1:12, 'XTickLabel', {'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
% xlabel('Month');
ylabel('Sea Surface Temperature (°C)');
legend('OSTIA_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');

% Korelasi SST
R12_sst = corr(sst_climatology_o(:), sst_climatology_g(:), 'rows','complete');
R13_sst = corr(sst_climatology_o(:), sst_climatology_e(:), 'rows','complete');

% Mean Difference SST
mean_diff_og = mean(sst_climatology_o - sst_climatology_g); % OSTIA - GLORYS
mean_diff_oe = mean(sst_climatology_o - sst_climatology_e); % OSTIA - ECCO

text(1, max([sst_climatology_o, sst_climatology_g, sst_climatology_e],[],'all') - 0.2, ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f °C\n\\Delta_{13} = %.2f °C'], ...
            R12_sst, R13_sst, mean_diff_og, mean_diff_oe), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

% title('Monthly Climatology of SST Teluk Tomini (2010-2019)');
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_SST_Tomini.png'), 'Resolution', 300);

% ==================== Create the climatology plot for SSS
figure();
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
plot(1:12, sal_climatology_m, 'g', 'LineWidth', 1.5); hold on;
plot(1:12, sal_climatology_g, 'r', 'LineWidth', 1.5); hold on;
plot(1:12, sal_climatology_e, 'b', 'LineWidth', 1.5); hold on;

grid on;
box on;
set(gca, 'XTick', 1:12, 'XTickLabel', {'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
% xlabel('Month');
ylabel('Salinity (PSU)');
legend('MULTIOBS_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');

% Korelasi SSS 
R12_sal = corr(sal_climatology_m(:), sal_climatology_g(:), 'rows','complete');
R13_sal = corr(sal_climatology_m(:), sal_climatology_e(:), 'rows','complete');

% Mean Difference SSS
mean_diff_sal_mg = mean(sal_climatology_m - sal_climatology_g);
mean_diff_sal_me = mean(sal_climatology_m - sal_climatology_e);

text(1, max([sal_climatology_m, sal_climatology_g, sal_climatology_e],[],'all'), ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f PSU\n\\Delta_{13} = %.2f PSU'], ...
            R12_sal, R13_sal, mean_diff_sal_mg, mean_diff_sal_me), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

% title('Monthly Climatology of SSS Teluk Tomini (2010-2019)');
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_SAL_Tomini.png'), 'Resolution', 300);

%% ================================================= MALUKU =================================================

%% GLORYS

%SST
sst_climatology_g = zeros(1, 12); % To store the average SST for each month

for month = 1:12

    monthly_indices_g = month:12:length(time); % Correctly get all indices for a given month

    % Extract SST data for the current month across all years
    sst_data_for_month_g = sst_g(:,:,monthly_indices_g);
    
    % Apply the spatial mask for Teluk Tomini to each time slice
    sst_masked_for_month_g = sst_data_for_month_g(repmat(maskMaluku, [1 1 size(sst_data_for_month_g, 3)]));
    
    % Calculate the mean SST for the current month within the masked area, over all years
    sst_climatology_g(month) = mean(sst_masked_for_month_g, 'omitnan');
end

%SSS
sal_climatology_g = zeros(1, 12); % To store the average Salinity for each month

for month = 1:12
    monthly_indices_g = month:12:length(time);

    sal_data_for_month_g = sal_g(:,:,monthly_indices_g);
    sal_masked_for_month_g = sal_data_for_month_g(repmat(maskMaluku, [1 1 size(sal_data_for_month_g, 3)]));
    
    sal_climatology_g(month) = mean(sal_masked_for_month_g, 'omitnan');
end

%% OSTIA

%SST
sst_climatology_o = zeros(1, 12); % To store the average SST for each month

for month = 1:12
    monthly_indices_o = month:12:length(time);
    sst_data_for_month_o = sst_o(:,:,monthly_indices_o);
    sst_masked_for_month_o = sst_data_for_month_o(repmat(maskMaluku, [1 1 size(sst_data_for_month_o, 3)]));    
    sst_climatology_o(month) = mean(sst_masked_for_month_o, 'omitnan');
end

%% MULTIOBS
%SSS
sal_climatology_m = zeros(1, 12); % To store the average Salinity for each month

for month = 1:12
    monthly_indices_m = month:12:length(time);

    sal_data_for_month_m = sal_m(:,:,monthly_indices_m);
    sal_masked_for_month_m = sal_data_for_month_m(repmat(maskMaluku_m, [1 1 size(sal_data_for_month_m, 3)]));
    
    sal_climatology_m(month) = mean(sal_masked_for_month_m, 'omitnan');
end

%% ECCO

%SST
sst_climatology_e = zeros(1, 12); % To store the average SST for each month

for month = 1:12
    monthly_indices_e = month:12:length(time_e);
    sst_data_for_month_e = sst_e(:,:,monthly_indices_e);
    sst_masked_for_month_e = sst_data_for_month_e(repmat(maskMaluku_e, [1 1 size(sst_data_for_month_e, 3)]));    
    sst_climatology_e(month) = mean(sst_masked_for_month_e, 'omitnan');
end

%SSS
sal_climatology_e = zeros(1, 12); % To store the average Salinity for each month

for month = 1:12
    monthly_indices_e = month:12:length(time);

    sal_data_for_month_e = sal_e(:,:,monthly_indices_e);
    sal_masked_for_month_e = sal_data_for_month_e(repmat(maskMaluku_e, [1 1 size(sal_data_for_month_e, 3)]));
    
    sal_climatology_e(month) = mean(sal_masked_for_month_e, 'omitnan');
end

%% Create the climatology plot for SST
figure();
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
plot(1:12, sst_climatology_o, 'g', 'LineWidth', 1.5); hold on;
plot(1:12, sst_climatology_g, 'r', 'LineWidth', 1.5); hold on;
plot(1:12, sst_climatology_e, 'b', 'LineWidth', 1.5); hold on;

grid on;
box on;
set(gca, 'XTick', 1:12, 'XTickLabel', {'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
% xlabel('Month');
ylabel('Sea Surface Temperature (°C)');
legend('OSTIA_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');

% Korelasi SST
R12_sst = corr(sst_climatology_o(:), sst_climatology_g(:), 'rows','complete');
R13_sst = corr(sst_climatology_o(:), sst_climatology_e(:), 'rows','complete');

% Mean Difference SST
mean_diff_og = mean(sst_climatology_o - sst_climatology_g); % OSTIA - GLORYS
mean_diff_oe = mean(sst_climatology_o - sst_climatology_e); % OSTIA - ECCO

text(1, max([sst_climatology_o, sst_climatology_g, sst_climatology_e],[],'all') - 0.2, ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f °C\n\\Delta_{13} = %.2f °C'], ...
            R12_sst, R13_sst, mean_diff_og, mean_diff_oe), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

% title('Monthly Climatology of SST Laut Maluku (2010-2019)');
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_SST_Maluku.png'), 'Resolution', 300);

% Create the climatology plot for SSS
figure();
set(gcf, 'Position', get(0, 'Screensize')) % Fullscreen
plot(1:12, sal_climatology_m, 'g', 'LineWidth', 1.5); hold on;
plot(1:12, sal_climatology_g, 'r', 'LineWidth', 1.5); hold on;
plot(1:12, sal_climatology_e, 'b', 'LineWidth', 1.5); hold on;

grid on;
box on;
set(gca, 'XTick', 1:12, 'XTickLabel', {'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
% xlabel('Month');
ylabel('Salinity (PSU)');
legend('MULTIOBS_{1}','GLORYS_{2}','ECCO_{3}','Interpreter', 'tex');

% Korelasi SSS 
R12_sal = corr(sal_climatology_m(:), sal_climatology_g(:), 'rows','complete');
R13_sal = corr(sal_climatology_m(:), sal_climatology_e(:), 'rows','complete');

% Mean Difference SSS
mean_diff_sal_mg = mean(sal_climatology_m - sal_climatology_g);
mean_diff_sal_me = mean(sal_climatology_m - sal_climatology_e);

text(1, max([sal_climatology_m, sal_climatology_g, sal_climatology_e],[],'all'), ...
    sprintf(['R_{12} = %.2f \nR_{13} = %.2f\n', ...
             '\\Delta_{12} = %.2f PSU\n\\Delta_{13} = %.2f PSU'], ...
            R12_sal, R13_sal, mean_diff_sal_mg, mean_diff_sal_me), ...
    'FontSize', 12, 'FontWeight', 'normal', 'Color', 'k', 'Interpreter', 'tex');

% title('Monthly Climatology of SSS Laut Maluku (2010-2019)');
exportgraphics(gcf, fullfile(outputFolder, 'Climatology_SAL_Maluku_.png'), 'Resolution', 300);

