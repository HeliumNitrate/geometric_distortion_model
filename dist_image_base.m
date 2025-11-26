function [ang_distort, rad_distort] = dist_image_base( ...
    samp_size_norm, img_rad_grid, img_ang_grid, constants, pol_degree)
% DIST_IMAGE_BASE
% ---------------------------------------------------------------
% Applies generic polynomial radial distortion to a polar grid.
%
% Inputs
%   samp_size_norm : Sampling resolution of the output Cartesian grid
%   img_rad_grid   : Input radial coordinates (undistorted)
%   img_ang_grid   : Input angular coordinates
%   constants      : Distortion coefficients [k1, k2, k3, ...]
%   pol_degree     : Polynomial powers for each coefficient
%
% Outputs
%   ang_distort : Angular map of distorted sampling grid
%   rad_distort : Radial map of distorted sampling grid
% ---------------------------------------------------------------

%% 1) Polynomial radial distortion model
%    r_distorted = r + k1*r^n1 + k2*r^n2 + ...
distorted_rad = img_rad_grid;
for i = 1:length(constants)
    distorted_rad = distorted_rad + ...
        constants(i) .* img_rad_grid.^pol_degree(i);
end

%% 2) Convert distorted polar grid → Cartesian
[dist_x, dist_y] = pol2cart(img_ang_grid, distorted_rad);

% Maximum extents of distorted coordinates
dist_x_max = max(dist_x(:));
dist_y_max = max(dist_y(:));

% Snap output grid to sampling resolution
dist_x_end = dist_x_max - rem(dist_x_max, samp_size_norm);
dist_y_end = dist_y_max - rem(dist_y_max, samp_size_norm);

% Output Cartesian sampling vectors
dist_x_row = -dist_x_end : samp_size_norm : dist_x_end;
dist_y_row = -dist_y_end : samp_size_norm : dist_y_end;

% Meshgrid for distorted sampling positions
[x_distort, y_distort] = meshgrid(dist_x_row, dist_y_row);

% Flip y-axis to match image coordinate system
y_distort = -y_distort;

%% 3) Convert final Cartesian grid → polar
[ang_distort, rad_distort] = cart2pol(x_distort, y_distort);

end
