function [mask, cx, cy] = create_mask_with_cursor(zAxis, xAxis, image, radius, cx, cy)
%CREATE_MASK_WITH_CURSOR Build a circular ROI mask, interactively or from centres.
%
%   This tool was used to draw the ROI masks in data/invivo_T2/roi_masks.
%   It is not called by the analysis scripts.
%
%   Interactive use:
%     [mask, cx, cy] = create_mask_with_cursor(zAxis, xAxis, image, radius)
%     Click in the displayed image to add circles of the given radius
%     (pixels); press Enter to finish.
%
%   Non-interactive use (reproduce a mask from saved centres):
%     mask = create_mask_with_cursor(zAxis, xAxis, image, radius, cx, cy)
%
%   Inputs
%     zAxis, xAxis - image coordinate axes [mm], used for the final display
%     image        - 2D image (e.g. a T2 map) defining the mask size
%     radius       - circle radius [pixels]
%     cx, cy       - circle centre [pixel indices]
%
%   Requires the Image Processing Toolbox (visboundaries).

[rows, cols] = size(image);
mask = false(rows, cols);
[X, Y] = meshgrid(1:cols, 1:rows);

if nargin == 6
    mask = (X - cx).^2 + (Y - cy).^2 <= radius^2;
    return
end

cx = [];
cy = [];

figure;
imagesc(image);
axis image;
clim([0 8]);
colormap jet
title('Click to add mask regions, press Enter when done');
hold on;

while true
    [x, y, button] = ginput(1);
    if isempty(button)
        break
    end

    cx = round(x);
    cy = round(y);

    circle = (X - cx).^2 + (Y - cy).^2 <= radius^2;
    mask = mask | circle;

    visboundaries(circle, 'Color', 'r');
end

hold off;

figure;
imagesc(zAxis, xAxis, mask);
axis image;
xlim([-48 48]);
title('Final mask');

end
