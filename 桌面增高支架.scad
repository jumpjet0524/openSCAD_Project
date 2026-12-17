// ==================================================
// 桌邊固定式層板支架 - 參數化工程模型 (一體成型全圓角版)
// ==================================================

$fn = 60; 

// ==================================================
// --- 【所有可修改尺寸參數區】 ---
// ==================================================

// 1. 核心結構尺寸
table_gap          = 17;  // 桌板預留縫隙
unified_width      = 20;  // 統一寬度 
wall_thickness     = 8;   // 統一厚度 (加厚)

// 【新增】全邊緣圓角設定
edge_radius        = 1.5; // 外圍所有邊緣的圓角半徑 (建議 1~2mm)

// 2. 達成目標的關鍵參數 
pillar_height_v    = 34;  // 斜高 (總高度: 底部厚8 + 斜高34 + 頂厚8 = 50mm)
pillar_angle       = 45;  // 斜柱傾斜角度
pillar_depth_x     = 30;  // 斜柱厚度

pillar_shift_x     = 61;  // 平移距離 (頂板中心距離擋板剛好 95mm)

// 3. 頂板與夾具深度
top_plate_length   = 120; // 頂板長度
clamp_depth        = 90;  // 夾具吃進桌面的深度

// 4. 螺絲孔尺寸 
screw_hole_dia     = 4.5; // 螺絲通孔直徑 
screw_head_dia     = 8.5; // 螺絲沉頭直徑

// ==================================================
// --- 空間坐標自動計算 (絕對精準，請勿更動) ---
// ==================================================

x_backstop = -clamp_depth/2 + wall_thickness;
x_pillar_bot = x_backstop + pillar_shift_x;
x_pillar_top = x_pillar_bot + (pillar_height_v / tan(pillar_angle));

z_clamp_top = (table_gap / 2) + wall_thickness; 
z_top_center = z_clamp_top + pillar_height_v + (wall_thickness / 2);


// ==================================================
// 核心組裝與挖孔
// ==================================================
color("White") {
    difference() {
        // 呼叫一體成型的圓角實體
        solid_bracket();
        
        // --- 以下為挖除螺絲孔 (維持銳利精準，不被圓角干擾) ---
        
        // 1. 底部固定桌板的沉頭孔 (由下往上鎖)
        clamp_height_outer = table_gap + (wall_thickness * 2);
        translate([4 - 20, 0, -clamp_height_outer/2])
            countersunk_hole(wall_thickness);
        translate([4 + 20, 0, -clamp_height_outer/2])
            countersunk_hole(wall_thickness);

        // 2. 頂部鎖木板的沉頭孔 (由下往上鎖)
        translate([x_pillar_top + (top_plate_length/2) - 15, 0, z_top_center - wall_thickness/2])
            countersunk_hole(wall_thickness);
        translate([x_pillar_top - ((top_plate_length/2) - 15), 0, z_top_center - wall_thickness/2])
            countersunk_hole(wall_thickness);
    }
}


// ==================================================
// 核心生成邏輯 (2D融合 -> 3D圓角)
// ==================================================

// 步驟一：繪製完美無縫的 2D 側視圖輪廓
module bracket_2d_profile() {
    clamp_height_outer = table_gap + (wall_thickness * 2);
    
    // 將三大結構在 2D 平面上完全融合 (Union)
    union() {
        // A. 底部 C 型夾
        difference() {
            square([clamp_depth, clamp_height_outer], center=true);
            translate([wall_thickness, 0])
                square([clamp_depth, table_gap], center=true);
        }
        
        // B. 中間斜柱
        mid_x = (x_pillar_bot + x_pillar_top) / 2;
        mid_z = z_clamp_top + (pillar_height_v / 2);
        tube_L = max(pillar_height_v * 3, 200); 
        
        difference() {
            translate([mid_x, mid_z])
                rotate(-(90 - pillar_angle)) // 2D 傾斜旋轉
                    square([pillar_depth_x, tube_L], center=true);
            
            // 2D 水平裁切，確保與上下平面完美齊平
            translate([0, z_clamp_top - 250])
                square([500, 500], center=true);
            translate([0, z_clamp_top + pillar_height_v + 250])
                square([500, 500], center=true);
        }
        
        // C. 頂板
        translate([x_pillar_top, z_top_center])
            square([top_plate_length, wall_thickness], center=true);
    }
}

// 步驟二：將 2D 輪廓轉為 3D 並執行全域邊緣圓角
module solid_bracket() {
    // 防呆：確保圓角不會大於板厚的一半導致破圖
    safe_radius = min(edge_radius, wall_thickness/2 - 0.1, unified_width/2 - 0.1);
    
    if (safe_radius <= 0) {
        rotate([90, 0, 0])
            linear_extrude(height = unified_width, center=true)
                bracket_2d_profile();
    } else {
        // 利用 Minkowski 魔法：先將體積內縮，擠出後再用圓球膨脹
        minkowski() {
            rotate([90, 0, 0])
                linear_extrude(height = unified_width - 2*safe_radius, center=true)
                    offset(r = -safe_radius) // 2D 輪廓內縮
                        bracket_2d_profile();
            
            // 膨脹用的 3D 圓球 (fn=20 兼顧美觀與渲染速度)
            sphere(r = safe_radius, $fn=20); 
        }
    }
}

// 貫穿沉頭孔子模組
module countersunk_hole(t) {
    translate([0, 0, -1])
        cylinder(d=screw_hole_dia, h=t + 2, center=false);
    cylinder(d1=screw_head_dia, d2=screw_hole_dia, h=t/2, center=false);
}