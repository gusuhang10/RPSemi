%It needs to run RP 30 times on each real-world dataset using the given
%parameters, and record the final appropriateness matrix of all unlabeled samples 
clear,clc,close all
load ecoli_S;%the S in DEMO.m
n=30;%30 runs
data=cell(1,n);
for k=1:n
    filename=sprintf('ecoli-%d.mat',k);
    tmp=load(filename);
    data{k}=tmp;
end
alfamat=[0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9];%different appropriateness threshold
coverage_risk=zeros(length(alfamat),2);%the first column is coverage, and the second column is risk
for k=1:n
    Fmat=data{k}.Ft;%the appropriateness matrix of all unlabeled samples when RP converges
    ListLabeled=data{k}.ListLabeled;
    Y=data{k}.Y;%the actual labels of all samples
    C=length(unique(Y));
    for c=1:C
        dispre(:,c)=S*Fmat(:,c);
    end
    [~,preY]=max(dispre,[],2);
    preY(ListLabeled)=[]; 
    appropriatenessmat=Fmat;
    appropriatenessmat(ListLabeled,:)=[];
    Y_real=Y;
    Y_real(ListLabeled)=[];
    for i=1:size(appropriatenessmat,1)
        each_row=appropriatenessmat(i,:);
        Yappro(i,1)=each_row(preY(i));
    end
    coverage_risk_t=[];
    for i=1:length(alfamat)
        index_a=find(Yappro>alfamat(i));
        coverage_risk_t(i,1)=length(index_a)/length(preY);
        coverage_risk_t(i,2)=1-sum(preY(index_a)==Y_real(index_a))/length(index_a);
    end
    coverage_risk=coverage_risk+coverage_risk_t;
    clear Fmat preY index_a Yappro each_row Y_real Y;
end
coverage_risk=coverage_risk./n;
plot(coverage_risk(:,1), coverage_risk(:,2), 'b-o', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'b');
xlabel('Coverage', 'FontSize', 14);
ylabel('Risk (Error Rate)', 'FontSize', 14);
%title('Selective Classification Curve on Phoneme Dataset', 'FontSize', 16);

%xlim([0.85, 1.01]);
%xtickformat('%.2f');
% ylim([0.2, 0.38]);
% yticks(0.2:0.02:0.38)

grid on;
set(gca, 'GridLineStyle', '--', 'GridAlpha', 0.6, 'FontSize',14);
set(gca, 'XDir', 'reverse');