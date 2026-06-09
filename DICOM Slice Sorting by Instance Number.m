% DICOM Slice Sorting by Instance Number
%
% Author: Malakeh Malekzadeh
%
% Description:
% This script automatically sorts DICOM images according to their
% InstanceNumber metadata field and saves the reordered images into
% a new DICOM series. Metadata are preserved whenever possible.
%
% Input:
%   - Folder containing DICOM files
%
% Output:
%   - Sorted DICOM series stored in a new "sorted" folder
%
% Requirements:
%   - MATLAB
%   - Image Processing Toolbox
%
% Applications:
%   - MRI, CT, PET, and SPECT image preprocessing
%   - Quantitative imaging workflows
%   - Dataset preparation for image analysis and AI pipelines

% Choose the folder containing your DICOM images
folder = uigetdir;
files = dir(fullfile(folder, '*.dcm'));

% Preallocate
numFiles = length(files);
info = cell(numFiles, 1);
instanceNumbers = zeros(numFiles, 1);

% Read DICOM metadata to get InstanceNumber
for i = 1:numFiles
    filename = fullfile(folder, files(i).name);
    info{i} = dicominfo(filename);
    if isfield(info{i}, 'InstanceNumber')
        instanceNumbers(i) = info{i}.InstanceNumber;
    else
        warning('File %s has no InstanceNumber. Using original order.', files(i).name);
        instanceNumbers(i) = i;  % fallback
    end
end

% Sort by InstanceNumber
[~, sortedIndices] = sort(instanceNumbers);

% Create output folder
outputFolder = fullfile(folder, 'sorted');
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

% Save sorted images
for i = 1:numFiles
    idx = sortedIndices(i);
    img = dicomread(fullfile(folder, files(idx).name));
    newName = sprintf('img_%03d.dcm', i);
    outputFile = fullfile(outputFolder, newName);

    try
        % Use 'CreateMode' 'Copy' to preserve metadata with unsupported SOPs
        dicomwrite(img, outputFile, info{idx}, 'CreateMode', 'Copy');
    catch ME
        warning('Could not write metadata for %s. Writing image only.', newName);
        dicomwrite(img, outputFile);  % fallback: no metadata
    end
end

disp('✅ Images sorted and saved in "sorted" folder.');
