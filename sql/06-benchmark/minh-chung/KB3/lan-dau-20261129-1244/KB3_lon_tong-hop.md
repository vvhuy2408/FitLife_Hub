# KB3 lượt đo đầu — FitLife_Task9_Chung_Lon_d89725933d3c

Mốc xét hạng UTC 2026-10-31T17:00:00; MaHV ca MOT_HV = 2720; 1 warmup + 5 lượt mỗi bản, warm cache, sqlcmd. A cộng HOA_DON 12 tháng; B đọc CHI_TIEU_THANG_HOI_VIEN.

## TOAN_BO

| Chỉ số (trung vị 5 lượt) | A | B | Giảm % |
| --- | ---: | ---: | ---: |
| LogicalReads | 346636 | 338527 | 2.34 |
| LobLogicalReads | 0 | 0 | n/a |
| CPU_ms | 969 | 827 | 14.65 |
| Elapsed_ms | 306 | 268 | 12.42 |

| Lượt | Logical reads | CPU ms | Elapsed ms | Compile CPU/elapsed ms | Reads theo bảng |
| --- | ---: | ---: | ---: | ---: | --- |
| KB3_lon_A_TOAN_BO_run01 | 346636 | 970 | 315 | 0/13 | HANG_HOI_VIEN=336380; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run02 | 346636 | 700 | 306 | 0/10 | HANG_HOI_VIEN=336380; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run03 | 346636 | 1032 | 289 | 13/13 | HANG_HOI_VIEN=336380; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run04 | 346636 | 969 | 306 | 14/14 | HANG_HOI_VIEN=336380; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run05 | 346636 | 752 | 284 | 11/11 | HANG_HOI_VIEN=336380; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run01 | 338527 | 827 | 266 | 13/13 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=336380; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run02 | 338527 | 689 | 253 | 10/10 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=336380; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run03 | 338527 | 936 | 276 | 10/10 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=336380; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run04 | 338527 | 955 | 291 | 0/10 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=336380; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run05 | 338527 | 653 | 268 | 10/10 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=336380; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |

## MOT_HV

| Chỉ số (trung vị 5 lượt) | A | B | Giảm % |
| --- | ---: | ---: | ---: |
| LogicalReads | 9848 | 13 | 99.87 |
| LobLogicalReads | 0 | 0 | n/a |
| CPU_ms | 123 | 0 | 100 |
| Elapsed_ms | 10 | 0 | 100 |

| Lượt | Logical reads | CPU ms | Elapsed ms | Compile CPU/elapsed ms | Reads theo bảng |
| --- | ---: | ---: | ---: | ---: | --- |
| KB3_lon_A_MOT_HV_run01 | 9848 | 125 | 10 | 0/5 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2; Worktable=0 |
| KB3_lon_A_MOT_HV_run02 | 9848 | 0 | 10 | 6/6 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2; Worktable=0 |
| KB3_lon_A_MOT_HV_run03 | 9848 | 125 | 10 | 0/6 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2; Worktable=0 |
| KB3_lon_A_MOT_HV_run04 | 9848 | 123 | 12 | 0/5 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2; Worktable=0 |
| KB3_lon_A_MOT_HV_run05 | 9848 | 47 | 27 | 5/5 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2; Worktable=0 |
| KB3_lon_B_MOT_HV_run01 | 13 | 0 | 0 | 0/3 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run02 | 13 | 0 | 0 | 0/4 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run03 | 13 | 0 | 0 | 0/3 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run04 | 13 | 0 | 0 | 0/3 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run05 | 13 | 0 | 0 | 0/3 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
