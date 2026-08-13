# AGENTS.md

CRC 校验的 FPGA 实现（Verilog-2001），Vivado 2017.4 + xsim 仿真，目标器件 xc7a35tcpg236-1。

## 验证流程（改代码后必做）

```bat
scripts\run_xsim.bat
```

- 日志在 `sim/xsim.log`，必须确认最后一行 `TEST PASSED`（tb 自检，失败打印 `TEST FAILED: n errors`）
- 仿真通过标准向量 "123456789"（字节 0x31..0x39）校验，期望结果：
  - `rtl/crc8.v` (poly 0x07, init 0x00, 无反转, xorout 0x00) → `0xF4`
  - `rtl/crc16.v` (CCITT-FALSE 0x1021, init 0xFFFF, 无反转, xorout 0x0000) → `0x29B1`
  - `rtl/crc32.v` (0x04C11DB7, init 0xFFFFFFFF, 输入输出反转, xorout 全 1) → `0xCBF43926`

## 编码约束

- 只用 Verilog-2001，禁止 SystemVerilog（2017.4 综合器限制）
- 模块名=文件名，一文件一模块；RTL 在 `rtl/`，tb 在 `tb/`
- 接口约定：`clk`、`rst_n`（低有效异步复位）；时序逻辑 `always @(posedge clk or negedge rst_n)` + 非阻塞 `<=`；组合逻辑 `always @(*)` + 阻塞 `=`
- RTL 禁用 `initial` 给寄存器赋初值；初值由复位/init 信号装载
- RTL 每个文件必须带 `` `timescale 1ns/1ps ``，否则 xelab 报 XSIM 43-4099

## 工具链坑

- `xvlog`/`xelab`/`xsim` 都是 .bat 包装器：在 `run_xsim.bat` 内必须用 `call` 调用，否则批处理在第一步后静默退出（exit 0 但后续步骤不执行）
- 仿真命令固定：`xvlog`（rtl+tb 一起）→ `xelab tb_crc -s tb_crc_sim` → `xsim tb_crc_sim -log xsim.log -runall`，均在 `sim/` 下执行

## 算法实现要点

- crc8/crc16 为 MSB-first 无反射：字节先 XOR 入寄存器再循环移位；crc16 是 `crc ^ {data, 8'h00}`（异或进**高**字节），写低字节会算错
- crc32 用反射算法：LSB-first 移位，poly 用反射值 `0xEDB88320`；输出端口已含 xorout（`raw ^ 0xFFFFFFFF`），复位/init 后输出为 0x00000000 属正常