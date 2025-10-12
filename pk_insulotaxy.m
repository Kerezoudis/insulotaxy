function pk_insulotaxy(data)

% function pk_insulotaxy(data)
%
%     Called by function pk_insulo_parse. Part of the "Insulotaxy" tool.
%     This is a program for rotating and reslicing brain imaging data into
%     Insular stereotactic space.
%     
%     Copyright (C) 2024. Panagiotis Kerezoudis. 
%     panagiotiskerezoudis@gmail.com
% 
%     This program is free software: you can redistribute it and/or modify
%     it under the terms of the GNU General Public License as published by
%     the Free Software Foundation, either version 3 of the License, or
%     (at your option) any later version.
% 
%     This program is distributed in the hope that it will be useful,
%     but WITHOUT ANY WARRANTY; without even the implied warranty of
%     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
%     GNU General Public License for more details.
% 
%     You should have received a copy of the GNU General Public License
%     along with this program.  If not, see <http://www.gnu.org/licenses/>.

%% Define AC-PC vector, MC point & Re-center image

% Unit-norm AC-PC vector
acpc_vec = (data.AC-data.PC)/(sum((data.AC-data.PC).^2).^.5); 
    
% Mid-commisural point (MCP)
acpc_mcp = (data.AC+data.PC)/2; 

% Re-center image on MCP
data.brain_info.mat(1:3, 4) = -data.brain_info.mat(1:3, 1:3) * acpc_mcp.'; 

%% Plane of midline symmetry

MLPlanepts = [data.AC; data.PC; data.ML1; data.ML2; data.ML3];
[pc_vecs, tmp, pc_vals] = pca(MLPlanepts); 

% Smallest eigenvalue = normal to plane   
[tmp, n] = min(abs(pc_vals)); 

% Vector defining norm of plane of symmetry (midline plane)
MLPlane_vec = pc_vecs(:, n).'; 

% NOTE: need to insert automatic left-right check, and reflect MLPlane vec 
% if pointing to left (because PCA can have "arbitrary" inversions.

% Define ventral-dorsal vector
VD_vec = cross(MLPlane_vec, acpc_vec); 

%% Set up rotation tracker

dpts = [[MLPlane_vec]; ...
        [acpc_vec]; ...
        [VD_vec]; ...
        [0 0 0]];

%% First need to rotate y-dim into AC-PC vec, which means rotate around 
% Zaxis and Xaxis

% Rotate about z -- (spherical-polar thought) - theta = atan(x/y)
theta0 = atan(acpc_vec(1)/acpc_vec(2));        
Rz = [...
     [cos(theta0) -sin(theta0) 0];...
     [sin(theta0) cos(theta0) 0];...
     [0 0 1]];    
 a = [Rz*data.brain_info.mat(1:3, 1:3)*dpts.'].'; % rotation tracker
    
% Rotate about x -- calculate rotation angle incorporate contraction in 
% AC-PC projection onto x after rotation about z (factor of 1/theta0)
phi1 = atan(acpc_vec(3)/(acpc_vec(2)/cos(theta0)));  
Rx = [...
     [1 0 0];...
     [0 cos(phi1) sin(phi1)];...
     [0 -sin(phi1)  cos(phi1)]];    
b = [Rx*a.'].'; % rotation tracker   

%% Then need to rotate x-dim into vector defining norm of plane of 
% symmetry, by rotating about Yaxis
    
% rotate about y -- y-axis is now coincident with rotated acpc, calculate 
% angle for rotation about y
eta2 = -atan(b(3, 1)/b(3, 3)); % brute force approach to get angle
    
Ry = [...
     [cos(eta2) 0 sin(eta2)];...
     [0 1 0];...
     [-sin(eta2) 0  cos(eta2)]];    
       
%% Housekeeping

clear a b n dpts tmp acpc_mcp acpc_vec MLP* VD* pc_* dt_projection 
clear theta0 phi1 eta2

%% Perform rotations and clipping

% Complete Matrix for Affine Transformation 
rot_mat_acpc = [[Ry*Rx*Rz*data.brain_info.mat(1:3,1:3) ...
    Ry*Rx*Rz*data.brain_info.mat(1:3,1:3)*data.brain_info.mat(1:3,4)]; ...
    [0 0 0 1]]; 
[data_acpc] = mri_rot_clip_pk(data, rot_mat_acpc);

% Recenter brain around middle commisural point
data_acpc.brain_info.mat(1:3, 4) = -data_acpc.MCP.'; 
    
%% Package and print ACPC data
    
data_acpc.brain_info.dim = size(data_acpc.brain_vol);
data_acpc.brain_info.mat(isnan(data_acpc.brain_info.mat)) = 1;
data_acpc.brain_info.dt = data.brain_info.dt;
tmp = data.brain_info.fname; 
tmp([-3:0]+end) = []; 

% Delete .nii from end, and add _acpc.nii
data_acpc.brain_info.fname = [tmp '_acpc.nii'];  

% Need to scale into standard ranges
spm_write_vol(data_acpc.brain_info, 5000*data_acpc.brain_vol); 
    
%% Ride along volumes

for k = 1:length(data.ridealong)
    % delete .nii from end, and add _acpc.nii
    tmpfname = data_acpc.ridealong(k).name; 
    tmpfname([-3:0]+end) = []; 
    tmpfname = [tmpfname '_acpc.nii']; 
    
    tmp = data_acpc.brain_info; 
    tmp.fname = tmpfname;

    % Need to scale into standard ranges
    spm_write_vol(tmp,data_acpc.ridealong(k).vol); 
end
        
%% Now Insular rotations and reslicing -- from AC-PC coordinates

if mean(data_acpc.CSulc(:, 1) - data_acpc.MCP(1)) > 0
    Hside = 'R';
elseif mean(data_acpc.CSulc(:, 1) - data_acpc.MCP(1)) < 0
    Hside = 'L';
else
    error('aaa, Insula not lateralized w.r.t. ac-pc')
end

% Insular axis based on selected points along central sulcus
[pc_vecs, dt_projection, pc_vals] = pca(data_acpc.CSulc);

% Note: This is in AC-PC space
InsulaAxis = pc_vecs(:, find(max(abs(pc_vals)))); 

% First rotate about Z
hz_ang0 = atan(InsulaAxis(1)/InsulaAxis(2));    
RzI = [...
      [cos(hz_ang0) -sin(hz_ang0) 0];...
      [sin(hz_ang0)  cos(hz_ang0) 0];...
      [0             0            1]];

% Then rotate about "new X" - angle contracted by cos(hz_ang0)
hx_ang1 = atan(InsulaAxis(3)/(InsulaAxis(2)/cos(hz_ang0)));  
RxI = [...
      [1  0            0];...
      [0  cos(hx_ang1) sin(hx_ang1)];...
      [0 -sin(hx_ang1) cos(hx_ang1)]]; 
    
%% Housekeeping
clear ans dt_projection pc_*
    
%% Rotate image and ride-alongs 
% (need to have one function call for all of this and clipping in actual program)

% Composite matrix of rotation
rot_mat_insula = [[RxI*RzI*Ry*Rx*Rz*data.brain_info.mat(1:3, 1:3) ...
    data.brain_info.mat(1:3,4)];
    [0 0 0 1]]; 
[data_insula] = mri_rot_clip_pk(data, rot_mat_insula);

% Recenter brain in insular coordinates
data_insula.brain_info.mat(1:3, 4) = -[mean(data_insula.CSulc(:, 1)); ...
    data_insula.LimPnt(2); ...
    mean(data_insula.CSulc(:, 3))]; 

%% Package and print insular data

data_insula.brain_info.dt = data.brain_info.dt;
data_insula.brain_info.dim = size(data_insula.brain_vol);
tmp = data.brain_info.fname;
tmp([-3:0]+end) = []; 

% Delete .nii from end, and add _insula.nii
data_insula.brain_info.fname = [tmp '_insula_' Hside '.nii']; 

% Need to scale into standard ranges
spm_write_vol(data_insula.brain_info, 5000*data_insula.brain_vol); 
    
%% Ride along volumes

for k = 1:length(data.ridealong)
    tmpfname = data_insula.ridealong(k).name; 
    tmpfname([-3:0]+end) = []; 
    
    % Delete .nii from end, and add _insula.nii
    tmpfname = [tmpfname '_insula_' Hside '.nii'];  
    tmp = data_insula.brain_info; 
    tmp.fname = tmpfname;

    % need to scale into standard ranges
    spm_write_vol(tmp, data_insula.ridealong(k).vol); 
end  

%% Save output

save([data.brain_info.fname(1:(end-4)) '_rotated_' Hside], 'data_acpc', ...
    'data_insula', 'InsulaAxis')



