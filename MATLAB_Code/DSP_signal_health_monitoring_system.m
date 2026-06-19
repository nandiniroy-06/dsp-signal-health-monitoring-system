% now using mathematical expressions finding the sawtooth wave
clc;
clear;

fs=1000;

 t=0:1/fs:0.5; 

A=5                     ;
f=10                    ;
phi=0                   ;

 y=A*sin(2*pi*f*t+phi)  ;   % clean signal

noise=7*randn(size(t))  ;  %white gaussian noise

z=9*sin(2*pi*30*t)      ;
signal=y+z;

 noisysignal=y+z+noise  ;

 % plot(t,noisysignal,'lineWidth',3);
 % grid on;


%FFT Analysis of Noisy signal
 X=fft(noisysignal);

 %frequency axis
 N=length(noisysignal);
 f=(0:N-1)*(fs/N)  ;


% 100 Hz FIR Low pass filter
 fc=100;
 order=50;
 h=fir1(50,fc/(fs/2));
 filterAnalyzer(h,1)

 filteredsignal=filter(h,1,noisysignal);

%Plotting in time domain
 figure
 subplot(2,1,1)
 plot(t,noisysignal);
 title('Before Filtering')

 subplot(2,1,2)
 plot(t,filteredsignal);
 title('After Filtering')


 %FFT Analysis Of FIR filtered signal
 Y=fft(filteredsignal);

figure
%fft graph plotting of noisy signal
subplot(2,1,1)
 X=fft(noisysignal);
 plot(f(1:floor(N/2)),abs(X(1:floor(N/2))),'lineWidth',3);

%fft graph plotting of filtered signal
subplot(2,1,2)
plot(f(1:floor(N/2)),abs(Y(1:floor(N/2))),'lineWidth',3);



  grid on             ;

  %IIR Filter
  [b,a]=butter(4,fc/(fs/2));
  iir_signal=filter(b,a,noisysignal);
  filterAnalyzer(b,a)


%time domain comparison for FIR and IIR filters
  figure
  subplot(3,1,1)
  plot(t,noisysignal)
  title('timedomain of noisy signal')

  subplot(3,1,2)
  plot(t,filteredsignal)
  title('FIR filtered signal')


  subplot(3,1,3)
  plot(t,iir_signal)
  title('IIR filtered signal')


%FFT Analysis and comparison  of IIR,FIR and noisy signal Filtered Signal
Z=fft(iir_signal);
 figure
 subplot(3,1,1)
 plot(f(1:floor(N/2)),abs(X(1:floor(N/2))),'lineWidth',3);
 title('FFT of noisy signal')

 subplot(3,1,2)
 plot(f(1:floor(N/2)),abs(Y(1:floor(N/2))),'lineWidth',3);
 title('FFT of FIR filtered signal')

 subplot(3,1,3)
 plot(f(1:floor(N/2)),abs(Z(1:floor(N/2))),'lineWidth',3);
 title ('FFT of IIR filtered signal')

 
% SNR before filtering

  signal_power=mean(signal.^2);
noise_before=noisysignal-signal;
noise_before_power=mean(noise_before.^2);
snr_before=10*log10(signal_power/noise_before_power);


% SNR after FIR filtering with Delay compensation
delay=order/2;

aligned_filtered=filteredsignal(delay+1:end);
aligned_signal=signal(1:end-delay);

noise_after=aligned_filtered-aligned_signal;
noise_after_power=mean(noise_after.^2);

snr_after=10*log10(signal_power/noise_after_power);


% SNR after IIR filtering 
noise_iir_after=iir_signal-signal;
noise_iir_after_power=mean(noise_iir_after.^2);

snr_iir_after=10*log10(signal_power/noise_iir_after_power);




%Display
fprintf('SNR Before Filtering =%.2f dB\n', snr_before);
fprintf('SNR After FIR Filtering=%.2f dB\n',snr_after);
fprintf('SNR After IIR Filtering=%.2f dB\n',snr_iir_after);
fprintf('Improvement = %.2f dB \n',snr_after-snr_before);
fprintf('Improvement = %.2f dB \n',snr_iir_after-snr_before);

% SNR analysis

if snr_after>20
    quality ='GOOD';
elseif snr_after>10
    quality='MODERATE';
else 
    quality='POOR';
end

fprintf('Signal Quality for FIR Filter= %s\n',quality);
fprintf('Signal Quality for IIR Filter= %s\n',quality);


%Feature Extraction 

rms_value_fir= rms(filteredsignal);
rms_value_iir = rms(iir_signal);

peak_value_fir=max(abs(filteredsignal));
peak_value_iir=max(abs(iir_signal));

mean_value_fir= mean(filteredsignal);
mean_value_iir=mean(iir_signal);

variance_value_fir=var(filteredsignal);
variance_value_iir=var(iir_signal);

fprintf('\n Feature Extraction Results... \n');
fprintf('FIR\n');
fprintf('RMS: %.4f\n', rms_value_fir);
fprintf('Peak value: %.4f\n', peak_value_fir);
fprintf('Variance:%.4f\n',variance_value_fir);
fprintf('mean value: %.4f\n',mean_value_fir);

fprintf('IIR\n');
fprintf('RMS: %.4f\n', rms_value_iir);
fprintf('Peak value: %.4f\n', peak_value_iir);
fprintf('Variance:%.4f\n',variance_value_iir);
fprintf('mean value: %.4f\n',mean_value_iir);

%reference signal for detection
normal_signal=filteredsignal;

rms_ref=rms(normal_signal);
peak_ref=max(abs(normal_signal));
mean_ref=mean(normal_signal);
variance_ref=var(normal_signal);

%thresholds to compare
rms_threshold=1.05*rms_ref;
var_threshold=1.05*variance_ref;
peak_threshold=1.05*peak_ref;
mean_threshold=1.05*mean_ref;

%Now for comparing the features with another signal (faulty) we introduce 
%a new signal with noise so we will filter out the noise and compare its
%features with the normal one

fault_component=1.5*sin(2*pi*300*t);
faulty_signal=signal+ 3*noise+ fault_component;

filtered_faulty_signal=filter(h,1,faulty_signal);
%FFT plotting of the faulty signal

W=fft(filtered_faulty_signal);

figure

%fft graph plotting of filtered  faulty signal
subplot(2,1,1)
plot(f(1:floor(N/2)),abs(W(1:floor(N/2))),'lineWidth',3);
title('fft faulty signal')

grid on             ;


rms_filtered_faulty_signal=rms(filtered_faulty_signal);
peak_filtered_faulty_signal=max(abs(filtered_faulty_signal));
variance_filtered_faulty_signal=var(filtered_faulty_signal);
mean_filtered_faulty_signal=mean(filtered_faulty_signal);

fprintf('RMS of faulty signal: %.4f\n', rms_filtered_faulty_signal);
fprintf('Peak value of faulty signal: %.4f\n', peak_filtered_faulty_signal);
fprintf('Variance of faulty signal:%.4f\n',variance_filtered_faulty_signal);
fprintf('mean value of faulty signal: %.4f\n',mean_filtered_faulty_signal);


if  rms_filtered_faulty_signal> rms_threshold || variance_filtered_faulty_signal>var_threshold
           fault_status ='FAULT DETECTED';
else
    fault_status = 'NORMAL';
end
 fprintf('FAULT STATUS : %s\n', fault_status);



 %% ==================== DSP SIGNAL HEALTH MONITORING DASHBOARD ====================

snr_gain = snr_after - snr_before;

figure('Name','DSP Signal Health Monitoring Dashboard', ...
       'NumberTitle','off', ...
       'Position',[100 50 1400 850], ...
       'Color','white');

tiledlayout(3,2,'TileSpacing','compact','Padding','compact');

%% -------------------------------------------------------------------------
% Original Noisy Signal
%% -------------------------------------------------------------------------

nexttile;

plot(t,noisysignal,'LineWidth',1.5);
title('Original Noisy Signal','FontWeight','bold');

xlabel('Time (s)');
ylabel('Amplitude');

grid on;

%% -------------------------------------------------------------------------
% FIR Filtered Signal
%% -------------------------------------------------------------------------

nexttile;

plot(t,filteredsignal,'LineWidth',1.5);
title('FIR Filtered Signal','FontWeight','bold');

xlabel('Time (s)');
ylabel('Amplitude');

grid on;

%% -------------------------------------------------------------------------
% FFT Before Filtering
%% -------------------------------------------------------------------------

nexttile;

plot(f(1:floor(N/2)),abs(X(1:floor(N/2))), ...
    'LineWidth',1.5);

title('FFT Before Filtering','FontWeight','bold');

xlabel('Frequency (Hz)');
ylabel('Magnitude');

xlim([0 fs/2]);

grid on;

%% -------------------------------------------------------------------------
% FFT After Filtering
%% -------------------------------------------------------------------------

nexttile;

plot(f(1:floor(N/2)),abs(Y(1:floor(N/2))), ...
    'LineWidth',1.5);

title('FFT After FIR Filtering','FontWeight','bold');

xlabel('Frequency (Hz)');
ylabel('Magnitude');

xlim([0 fs/2]);

grid on;

%% -------------------------------------------------------------------------
% Feature Summary
%% -------------------------------------------------------------------------

nexttile;

text(0.05,0.92,'FEATURE SUMMARY', ...
    'FontSize',14,'FontWeight','bold');

text(0.05,0.80,sprintf('RMS             : %.4f',rms_value_fir), ...
    'FontSize',12);

text(0.05,0.68,sprintf('Peak Value      : %.4f',peak_value_fir), ...
    'FontSize',12);

text(0.05,0.56,sprintf('Mean Value      : %.4f',mean_value_fir), ...
    'FontSize',12);

text(0.05,0.44,sprintf('Variance        : %.4f',variance_value_fir), ...
    'FontSize',12);

text(0.05,0.32,sprintf('SNR Before      : %.2f dB',snr_before), ...
    'FontSize',12);

text(0.05,0.20,sprintf('SNR After       : %.2f dB',snr_after), ...
    'FontSize',12);

text(0.05,0.08,sprintf('SNR Gain        : %.2f dB',snr_gain), ...
    'FontSize',12);

text(0.05,-0.04,sprintf('Signal Quality  : %s',quality), ...
    'FontSize',12,'FontWeight','bold');

axis off;

title('Performance Metrics','FontWeight','bold');

%% -------------------------------------------------------------------------
% Fault Status
%% -------------------------------------------------------------------------

nexttile;

if strcmp(fault_status,'FAULT DETECTED')

    text(0.15,0.55,'FAULT DETECTED', ...
        'FontSize',24, ...
        'FontWeight','bold', ...
        'Color','red');

    text(0.18,0.35,'Anomaly exceeds threshold', ...
        'FontSize',14);

else

    text(0.32,0.55,'NORMAL', ...
        'FontSize',24, ...
        'FontWeight','bold', ...
        'Color',[0 0.6 0]);

    text(0.18,0.35,'Signal within threshold limits', ...
        'FontSize',14);

end

axis off;

title('System Health Status','FontWeight','bold');

%% -------------------------------------------------------------------------
% Overall Dashboard Title
%% -------------------------------------------------------------------------

sgtitle('DSP-Based Signal Health Monitoring System', ...
        'FontSize',18, ...
        'FontWeight','bold');

%% -------------------------------------------------------------------------
% Save Dashboard
%% -------------------------------------------------------------------------

saveas(gcf,'DSP_dashboard.png');


























































  writematrix(h,'fir_coefficients.csv')





