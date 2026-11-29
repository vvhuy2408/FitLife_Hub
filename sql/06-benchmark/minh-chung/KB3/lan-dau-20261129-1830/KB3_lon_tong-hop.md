# KB3 lượt đo đầu — FitLife_Task9_Chung_Lon_d89725933d3c

Mốc xét hạng UTC 2026-10-31T17:00:00; MaHV ca MOT_HV = 2720; 1 warmup + 5 lượt mỗi bản, warm cache, sqlcmd. A cộng HOA_DON 12 tháng; B đọc CHI_TIEU_THANG_HOI_VIEN.

## TOAN_BO

| Chỉ số (trung vị 5 lượt) | A | B | Giảm % |
| --- | ---: | ---: | ---: |
| LogicalReads | 10264 | 2155 | 79 |
| LobLogicalReads | 0 | 0 | n/a |
| CPU_ms | 357 | 312 | 12.61 |
| Elapsed_ms | 143 | 147 | -2.8 |

| Lượt | Logical reads | CPU ms | Elapsed ms | Compile CPU/elapsed ms | Reads theo bảng |
| --- | ---: | ---: | ---: | ---: | --- |
| KB3_lon_A_TOAN_BO_run01 | 10264 | 218 | 151 | 9/9 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run02 | 10264 | 345 | 143 | 0/9 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run03 | 10264 | 357 | 143 | 0/9 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run04 | 10264 | 409 | 147 | 10/10 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_A_TOAN_BO_run05 | 10264 | 422 | 142 | 9/9 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run01 | 2155 | 312 | 146 | 0/12 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run02 | 2155 | 418 | 148 | 8/8 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run03 | 2155 | 267 | 148 | 0/8 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run04 | 2155 | 186 | 147 | 8/8 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |
| KB3_lon_B_TOAN_BO_run05 | 2155 | 439 | 142 | 0/8 | CHI_TIEU_THANG_HOI_VIEN=1729; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=418; Workfile=0; Worktable=0 |

## MOT_HV

| Chỉ số (trung vị 5 lượt) | A | B | Giảm % |
| --- | ---: | ---: | ---: |
| LogicalReads | 9848 | 13 | 99.87 |
| LobLogicalReads | 0 | 0 | n/a |
| CPU_ms | 125 | 0 | 100 |
| Elapsed_ms | 9 | 0 | 100 |

| Lượt | Logical reads | CPU ms | Elapsed ms | Compile CPU/elapsed ms | Reads theo bảng |
| --- | ---: | ---: | ---: | ---: | --- |
| KB3_lon_A_MOT_HV_run01 | 9848 | 125 | 9 | 0/5 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_A_MOT_HV_run02 | 9848 | 0 | 9 | 3/3 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_A_MOT_HV_run03 | 9848 | 126 | 9 | 0/3 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_A_MOT_HV_run04 | 9848 | 126 | 9 | 0/4 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_A_MOT_HV_run05 | 9848 | 107 | 11 | 0/4 | HANG_HOI_VIEN=8; HOA_DON=9838; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run01 | 13 | 0 | 0 | 0/3 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run02 | 13 | 0 | 0 | 4/4 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run03 | 13 | 0 | 0 | 0/4 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run04 | 13 | 0 | 0 | 4/4 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
| KB3_lon_B_MOT_HV_run05 | 13 | 0 | 0 | 0/3 | CHI_TIEU_THANG_HOI_VIEN=3; HANG_HOI_VIEN=8; TAI_KHOAN_LOYALTY=2 |
