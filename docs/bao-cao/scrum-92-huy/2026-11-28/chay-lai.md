# Chạy lại SCRUM-92 trên SQL Server 2022

## Chuẩn bị mã nguồn

Dùng PowerShell 7, Node theo engines của package, sqlcmd, Edge và ODBC Driver 17. Tài khoản Windows cần quyền tạo CSDL thử trên localhost\MSSQL2022.

Từ gốc repo, tạo worktree cho đúng commit đã thử. Thư mục đích cần chưa tồn tại.

    git worktree add --detach ../FitLife_Hub-scrum92-review 3fbb171b6708978f35540fe70e9f28e75f578d19
    Set-Location ../FitLife_Hub-scrum92-review

Từ gốc worktree mới, cài dependency theo lockfile.

    Push-Location web/backend
    npm.cmd ci --no-audit --no-fund
    Pop-Location
    Push-Location web/frontend
    npm.cmd ci --no-audit --no-fund
    Pop-Location

## Nạp CSDL mới

Các lệnh dưới chạy tại gốc worktree. Loader từ chối tên CSDL đã tồn tại. Mỗi lần chạy lại cần một tên mới và seed mới. Ngày tập dùng hôm qua theo giờ Việt Nam để chuẩn bị lịch sử.

    $testServer = 'localhost\MSSQL2022'
    $testDb = 'FitLife_Task7_Scrum92_SQL2022_' + [guid]::NewGuid().ToString('N').Substring(0,8)
    $testDay = [datetime]::UtcNow.AddHours(7).AddDays(-1).ToString('yyyy-MM-dd')
    $testOutput = Join-Path (Get-Location).Path ('.local/scrum92-' + $testDb)
    New-Item -ItemType Directory -Path $testOutput
    Start-Transcript -Path (Join-Path $testOutput 'nap-csdl.log')
    ./scripts/nap-task5-chung.ps1 -ServerInstance $testServer -TenCsdl $testDb -NgayTap $testDay
    ./scripts/cai-task8-quyen.ps1 -ServerInstance $testServer -TenCsdl $testDb
    sqlcmd -S $testServer -E -C -b -I -f 65001 -d $testDb -i sql/04-procedure-function/cai-task7-pt.sql
    sqlcmd -S $testServer -E -C -b -I -f 65001 -d $testDb -i web/backend/src/modules/hoi-vien/quyen-service-hoi-vien.sql
    sqlcmd -S $testServer -E -C -b -I -f 65001 -d $testDb -i scripts/task7-kb7-chuan-bi.sql
    Stop-Transcript

Kiểm tra từng lệnh thành công trước khi chạy lệnh tiếp. Các lệnh sqlcmd cần exit code 0. Lượt 28/11 dùng ngày tập 27/11/2026. Seed này phục vụ ca SCRUM-92 với mã hội viên 2 và 6, gói 1 và 2.

## Chạy Edge, API và SQL

Tiếp tục trong cùng PowerShell, từ gốc worktree. Cổng 3117 và 5317 cần trống. Runner sử dụng env của tiến trình và tài khoản tạm riêng.

    $env:SCRUM92_SERVER = $testServer
    $env:SCRUM92_DATABASE = $testDb
    $env:SCRUM92_COMMIT = (git rev-parse HEAD)
    $env:SCRUM92_OUTPUT_DIR = $testOutput
    node scripts/scrum92-browser.mjs 2>&1 | Tee-Object -FilePath (Join-Path $testOutput 'browser-console.log')

Runner tự khởi động Express và Vite, tạo ba tài khoản thử, đăng nhập bằng Edge, thực hiện 11 ca rồi đóng trình duyệt/dịch vụ và xóa file tài khoản tạm. Có thể đặt SCRUM92_SOURCE_DIR nếu mã nguồn nằm ở thư mục khác. Khi dùng biến này, SCRUM92_COMMIT phải trùng SHA của mã nguồn đó.

Đầu ra gồm doi-soat-sql.json, browser-console.log và images/*.png. JSON cần status bằng pass, cases có 11 ca và captures có 7 ảnh. Truy vấn SQL và thời điểm chụp nằm trong cùng JSON. CSDL được giữ lại để đối chiếu. Ca thử có ghi hóa đơn, đăng ký, check-in, đánh giá và lịch PT tương lai, do đó lượt tiếp theo cần seed mới.

## Hồi quy và build

Từ gốc worktree, chạy lần lượt.

    Push-Location web/backend
    npm.cmd run test:huy 2>&1 | Tee-Object -FilePath (Join-Path $testOutput 'backend-tests.log')
    Pop-Location
    Push-Location web/frontend
    npm.cmd run test:huy 2>&1 | Tee-Object -FilePath (Join-Path $testOutput 'frontend-tests.log')
    npm.cmd run build 2>&1 | Tee-Object -FilePath (Join-Path $testOutput 'frontend-build.log')
    Pop-Location

Lượt đã ghi nhận ngày 28/11 đạt 34 backend, 21 frontend và build thành công trên code 3fbb171. [Kết quả đầy đủ](ket-qua.md).
