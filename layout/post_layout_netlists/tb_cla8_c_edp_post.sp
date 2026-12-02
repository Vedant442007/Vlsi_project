* Part II(c): use the measured results from parts II(a) and II(b).
.param baseline_tpd_ps=744.5965 simd0_tpd_ps=774.0327
.param baseline_mw=5.99885 simd0_mw=6.02292
.csparam t_base_ns={baseline_tpd_ps/1000}
.csparam t_simd_ns={simd0_tpd_ps/1000}
.csparam p_base_mw={baseline_mw}
.csparam p_simd_mw={simd0_mw}

.control
let baseline_edp_pj_ns = p_base_mw*t_base_ns^2
let simd0_edp_pj_ns = p_simd_mw*t_simd_ns^2
let edp_penalty_pct = 100*(simd0_edp_pj_ns-baseline_edp_pj_ns)/baseline_edp_pj_ns
print baseline_edp_pj_ns simd0_edp_pj_ns edp_penalty_pct
quit
.endc
.end
