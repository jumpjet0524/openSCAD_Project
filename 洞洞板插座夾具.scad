// ==================================================
// 洞洞板左右成對夾具托架 - 參數化工程模型 (通透無側板ㄈ字型版)
// ==================================================

$fn = 60; // 設定圓柱與圓角的平滑度

// ==================================================
// --- 【所有可修改尺寸參數區】 ---
// ==================================================

// 1. 洞洞板標準參數
pegboard_hole_spacing  = 16.0; // 孔洞中心間距 16mm
pegboard_hole_diameter = 4.0;  // 孔洞直徑
pegboard_thickness     = 3.0;  // 洞洞板厚度

// 2. 夾具主體與夾持空間參數
// 寬度自動設定為「孔距 + 左右邊距」，剛好容納兩個掛鉤
body_width       = pegboard_hole_spacing + 12; 
clamp_gap        = 18;  // 夾具內部的淨夾持高度 (ㄈ字型開口的內徑高度)
clamp_depth      = 40;  // 上下板同寬，吃進物品的總深度 (40mm)
wall_thickness   = 3;   // 板材統一厚度 (3mm)
baffle_height    = 6;   // 上下小擋板統一折邊高度 (從最前端往內縮 M 型止擋勾)

// 3. 掛鉤與定位柱參數
hook_length_back = pegboard_thickness + 2; // 向後穿透的深度
hook_length_up   = 6;   // 向上扣住的長度
peg_length       = 6;   // 底部定位柱長度

// ==================================================
// 渲染場景：左右獨立顯示 (目前兩邊已無側板，方向變為對稱排版方便列印)
// ==================================================

color("Red") {
    // 渲染第一組配件 (往左平移)
    translate([-body_width - 10, 0, 0])
        pegboard_clamp_bracket();

    // 渲染第二組配件 (往右平移)
    translate([10, 0, 0])
        pegboard_clamp_bracket();
}

// ==================================================
// 核心模組：單一夾具托架生成邏輯 (已移除側板)
// ==================================================

module pegboard_clamp_bracket() {
    // 計算夾具整體的外部總高度 (內淨高 + 上下兩片板厚)
    body_height = clamp_gap + (wall_thickness * 2);

    union() {
        // --- 1. 側面「ㄈ」字型幾何主體 (兩側完全打通) ---
        
        // A. 背板 (靠在洞洞板上的垂直牆面，位於 Y=0)
        cube([body_width, wall_thickness, body_height]);

        // B. 底板 (下板，從背板底部往前延伸)
        cube([body_width, clamp_depth, wall_thickness]);

        // C. 上板 (與底板完全同寬同深，位於最高點)
        translate([0, 0, body_height - wall_thickness])
            cube([body_width, clamp_depth, wall_thickness]);

        // 【修正】已將舊版的「D. 側邊擋板」程式碼完全移除，實現左右通透。

        // E. 前下擋板 (折邊)：位於底板最前端，往上直立突起
        translate([0, clamp_depth - wall_thickness, wall_thickness])
            cube([body_width, wall_thickness, baffle_height]);

        // F. 前上擋板 (折邊)：位於上板最前端，往下垂直懸掛
        translate([0, clamp_depth - wall_thickness, body_height - wall_thickness - baffle_height])
            cube([body_width, wall_thickness, baffle_height]);


        // --- 2. 背部掛鉤與定位柱 (精準對齊 16mm 孔距) ---
        
        // 設定 Z 軸高度：掛鉤在接近夾具上方，定位柱往下錯開 16mm 
        hook_z = body_height - 4;
        peg_z  = hook_z - pegboard_hole_spacing;

        // 設定 X 軸位置：讓兩個掛鉤在背板上置中對齊
        peg_x1 = (body_width / 2) - (pegboard_hole_spacing / 2);
        peg_x2 = (body_width / 2) + (pegboard_hole_spacing / 2);

        // 生成左側掛鉤與定位柱
        translate([peg_x1, 0, hook_z]) top_hook();
        translate([peg_x1, 0, peg_z])  back_peg();

        // 生成右側掛鉤與定位柱
        translate([peg_x2, 0, hook_z]) top_hook();
        translate([peg_x2, 0, peg_z])  back_peg();
    }
}

// ==================================================
// 掛鉤與定位柱子模組
// ==================================================

module top_hook() {
    // A. 向後穿過洞洞板 (-Y方向)
    rotate([90, 0, 0]) 
        cylinder(d=pegboard_hole_diameter, h=hook_length_back);
    
    // B. 轉角處的圓球修飾
    translate([0, -hook_length_back, 0]) 
        sphere(d=pegboard_hole_diameter);
    
    // C. 向上扣住 (+Z方向)
    translate([0, -hook_length_back, 0]) 
        cylinder(d=pegboard_hole_diameter, h=hook_length_up);
    
    // D. 頂端防刮手圓角
    translate([0, -hook_length_back, hook_length_up]) 
        sphere(d=pegboard_hole_diameter);
}

module back_peg() {
    // 向後插的直柱 (-Y方向)
    rotate([90, 0, 0]) 
        cylinder(d=pegboard_hole_diameter, h=peg_length);
        
    // 末端防刮手圓角
    translate([0, -peg_length, 0]) 
        sphere(d=pegboard_hole_diameter);
}