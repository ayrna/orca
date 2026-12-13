% SVMOP must not depend on the row order of the training set.
% The training patterns are reordered so that the classes are interleaved.
% The test accuracy must match the accuracy obtained with the original
% order. The tolerance covers the random cross-validation that libsvm uses
% to estimate probabilities (see https://github.com/ayrna/orca/issues/19).
allowedError = 0.05;
method = 'SVMOP';

% Interleave the rows of the training set
n = size(train.patterns,1);
perm = [1:2:n 2:2:n];
trainShuffled.patterns = train.patterns(perm,:);
trainShuffled.targets = train.targets(perm);

% Clear parameter struct
clear param;
param.C = 10;
param.k = 10;

% Run the algorithm with both row orders
infoOrdered = SVMOP().fitpredict(train,test,param);
infoShuffled = SVMOP().fitpredict(trainShuffled,test,param);

accTestOrdered = CCR.calculateMetric(confusionmat(infoOrdered.predictedTest,test.targets));
accTestShuffled = CCR.calculateMetric(confusionmat(infoShuffled.predictedTest,test.targets));
accTrainShuffled = CCR.calculateMetric(confusionmat(infoShuffled.predictedTrain,trainShuffled.targets));

% Report accuracy
fprintf('Performing row order test for %s\n', method);
fprintf('Accuracy Test (original order) %f, Accuracy Test (shuffled order) %f, Accuracy Train (shuffled order) %f\n',accTestOrdered,accTestShuffled,accTrainShuffled);

if abs(accTestOrdered-accTestShuffled)<allowedError
    fprintf('Test accuracy does not depend on the row order\n');
else
    error('Test accuracy depends on the row order of the training set');
end
