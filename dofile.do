 import excel "C:\Users\86156\Desktop\equip_with_assetuncut.xlsx", sheet("equip_with_assetuncut") firstrow clear
 drop if 专精 ==1
 destring Assetuncut,replace
	
	
* --- 1. 清理并初始化分类 ---
cap drop plot_group
gen plot_group = "Others"

* 逻辑增强：根据属性关键词抓取装备（只要满足其一即可归类）
replace plot_group = "Physical" if (物理攻击 > 0 & 物理攻击 < .) | (攻击速度 > 0 & 攻击速度 < .) | (暴击率 > 0 & 暴击率 < .)
replace plot_group = "Magic"    if (法术攻击 > 0 & 法术攻击 < .) | (最大法力 > 0 & 最大法力 < .)
replace plot_group = "Defense"  if (物理防御 > 0 | 法术防御 > 0 | 最大生命 > 0) & plot_group == "Others"

* --- 2. 构造 Total 组 ---
* 复制一份完整数据标记为 Total，确保 4 个组的总数对齐
expand 2, gen(is_total)
replace plot_group = "Total" if is_total == 1

* --- 3. 排序与标签 (按 Total -> 物理 -> 法术 -> 防御 顺序排列) ---
encode plot_group, gen(group_id)
label define group_lbl 1 "Defense" 2 "Magic" 3 "Others" 4 "Physical" 5 "Total", modify
* 注意：我们只画其中 4 个，排除 "Others"
set scheme s1color

* 绘图 (使用 hbox 使布局更专业)
graph hbox Assetuncut if plot_group != "Others", ///
    over(group_id, gap(60) label(labsize(small))) ///  // gap 增大间距，避免拥挤
    title("{bf:Asset Uncut Distribution: Role-based Analysis}", size(medium) pos(12) color(black)) ///
    ytitle("Assetuncut (Mean Value per Component)", size(small)) ///
    ylabel(#6, grid gstyle(dot) glwidth(vthin) glcolor(gs15)) /// // 极细点状网格辅助线
    ///
    /* 箱体美化 */ ///
    box(1, fcolor(gs14) lcolor(black) lwidth(vthin)) ///  // 浅灰色填充
    medline(lcolor(cranberry) lwidth(medium)) ///         // 红色中位数线（Nature 视觉锚点）
    marker(1, mcolor(black%25) msymbol(oh) msize(vsmall)) /// // 透明离群点
    ///
    /* 布局微调 */ ///
    graphregion(color(white)) ///
    plotregion(lstyle(none)) ///
    aspect(0.5) ///                                      // 调整长宽比为黄金比例
    name(BoxPlot_Nature, replace)

* 导出高清图
graph export "Assetuncut_Nature_Layout.png", as(png) width(3200) replace
