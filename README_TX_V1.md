# Open Photonic GPU (OPGPU) — Specification and Base Code (CC0 1.0)

Open architecture and defensive prior art (*Prior Art*) for a disaggregated photonic accelerator that can operate as **Optical RAM, GPU, NPU, and TPU** through accordion-folded polymer sheets immersed in distilled water, ternary logic based on Fabry-Pérot membranes (`+1`, `-1`, `0`), and an FPGA-based PCIe transceiver with QSFP28 ports.

## Repository Structure
* `rtl/`: Verilog controller (`opgpu_odd_controller.v`) and testbench (`tb_opgpu_odd_controller.v`) for reading the passive optical descriptor (`ODD`, 32-bit) and automatic switching to cross-loopback test mode (*Cross-Loopback*).
* `driver/`: Base PCIe driver for the Linux kernel (`opgpu_pci_drv.c`).
* `plugins/`: Native C++ integration for **OpenVINO Runtime** (`opgpu_openvino_plugin.cpp`) and **OpenCL 3.0 ICD** bridge (`opgpu_opencl_icd.cpp`).
* `sim/`: Physics simulation suite and independent validation by role (`opgpu_multi_role_bench.py`).
* `docs/`: Technical specification in MediaWiki format (`OPGPU_Wikipedia.wiki`).

## License and Prior Art
Published under **CC0 1.0 Universal (Public Domain)**. It is a public disclosure and defensive prior art (*Prior Art*) to ensure Freedom to Operate (*FTO*) and prevent restrictive patents.
