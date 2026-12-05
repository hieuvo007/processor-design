# Verification - Enhanced 9-bit Processor (Lab 05)

Thư mục này lưu bộ testbench tự kiểm tra (self-checking), script chạy mô phỏng ModelSim và kết quả tổng hợp phần cứng của toàn hệ thống `system_top` (ghép nối trong `../system/`).

## 1. Tóm tắt kết quả kiểm chứng
- **Mô phỏng chức năng (ModelSim 10.5b)**: Cả 3 cấp testbench (`tb_datapath.sv`, `tb_processor.sv`, `tb_system.sv`) đều biên dịch `0 Errors, 0 Warnings` và đạt **`ALL PASS`** (mô phỏng mức hệ thống hoàn tất tại **`2631 ns`**, kiểm tra đầy đủ Reset, đồng bộ `Run_sync`, tập lệnh 9-bit, truy xuất RAM/LEDs, bảo vệ vùng cấm `0x100` và vòng lặp PC `R7`).
- **Tổng hợp phần cứng (Quartus Prime 18.1 - Cyclone V `5CSEMA5F31C6`)**: Biên dịch thành công **`0 errors`**, sử dụng **127 ALMs (< 1%)**, **150 thanh ghi**, **1.152 block memory bits** (`sync_sram` ánh xạ đúng vào khối RAM cứng M10K nạp từ `program.mif`).
- **Phân tích định thời (Clock 50 MHz / 20 ns)**: Tại góc chậm nhất Slow 1100mV 85C đạt **`Fmax = 104.77 MHz`** (> 50 MHz), **`Setup Slack = +10.455 ns`**, **`Hold Slack = +0.370 ns`**, `TNS = 0.000`.

## 2. Cấu trúc thư mục
- `tb/`: Các file testbench `tb_datapath.sv`, `tb_processor.sv`, `tb_system.sv`.
- `scripts/`: Script chạy tự động `run_sys.do` và script căn khung sóng `shots.do`.
- `results/simulation/`: Log `transcript_all_pass.txt` và 5 ảnh chụp Transcript + Waveform.
- `results/quartus/`: Báo cáo `.flow.rpt`, `.sta.rpt`, ảnh Flow Summary, Timing 50 MHz và 3 sơ đồ RTL Viewer.

## 3. Hướng dẫn chạy nhanh trên ModelSim
Đặt chung các file RTL (`datapath/basic_components.sv`, `datapath/register_file.sv`, `datapath/datapath.sv`, `control_unit/lab05/control_unit_lab05.sv`, và toàn bộ `system/*`) cùng `tb/tb_system.sv`, `scripts/run_sys.do`, `scripts/shots.do` vào một thư mục làm việc, mở ModelSim và gõ tại cửa sổ Transcript:
```tcl
do run_sys.do
do shots.do
```
Sau đó có thể gõ `shot1`, `shot2`, `shot3`, `shot4` để phóng to từng phân đoạn dạng sóng tiêu biểu.

## 4. Triển khai trên Kit FPGA DE10-Standard
- Thư mục `../de10_board/` chứa project Quartus Prime 18.1 độc lập (`DE10_Standard_Lab5.qpf`) và file bitstream `output_files/DE10_Standard_Lab5.sof` nạp trực tiếp cho kit Terasic DE10-Standard (`5CSXFC6D6F31C6`).
