import glob
import logging
from pathlib import Path

import cocotb
from cocotb.triggers import ReadWrite, RisingEdge, Timer

from test_helpers import generate_runner, get_source_files
from src.code.assembler import assemble_code


async def generate_clock(dut):
    """Generate clock pulses."""

    while True:
        dut.clk.value = 0
        await Timer(1, unit="ns")
        dut.clk.value = 1
        await Timer(1, unit="ns")


async def qspi_slave(dut, payload: list[int] | None = None):
    await dut.qspi_chip_select.falling_edge

    await dut.qspi_serial_clk.rising_edge

    assert dut.qspi_data_out_en.value
    opcode = int(dut.qspi_data_out.value) << 4

    await dut.qspi_serial_clk.rising_edge

    opcode |= int(dut.qspi_data_out.value)

    print(opcode)
    for _ in range(2):
        await dut.qspi_serial_clk.rising_edge

    if opcode & 1:
        assert not dut.qspi_data_out_en.value
        for val in payload:
            assert val & 0xFF == val
            await dut.qspi_serial_clk.falling_edge
            dut.qspi_data_in.value = (val & 0xFF) >> 4
            await dut.qspi_serial_clk.falling_edge
            dut.qspi_data_in.value = (val & 0xFF) & 0xF

    else:
        pass

    logging.info("QSPI slave finished")


def read_instr_mem(machine_code_file: str | Path) -> list[int]:
    byte_data = None
    with open(machine_code_file, "rb") as f:
        byte_data = f.read()
    assert (len(byte_data) & 0b111) == 0  # Len of file must be multiple of 8
    mem = []
    for i in range(0, len(byte_data), 8):
        # Read into an instruction little endian
        # instr = 0
        # instr |= byte_data[i] | (byte_data[i + 1] << 8)
        # instr |= (byte_data[i + 2] | (byte_data[i + 3] << 8)) << 16
        # instr |= (byte_data[i + 4] | (byte_data[i + 5] << 8)) << 32
        # instr |= (byte_data[i + 6] | (byte_data[i + 7] << 8)) << 48

        # Fill data big endian
        mem.extend(byte_data[i : i + 8][::-1])
    return mem


def get_test_files() -> list[tuple[str, str]]:
    code_dir = Path(__file__).parent / "../src/code"
    tests = glob.glob("*.tta", root_dir=code_dir)

    cases = []

    for test in tests:
        assembly = code_dir / test
        test_file = assembly.parent / (assembly.stem + ".mc")
        assemble_code(assembly, test_file)

        answer_file = None
        answer_path = test_file.parent / (test_file.stem + ".correct")
        if answer_path.exists():
            answer_file = answer_path
        cases.append((test_file, answer_file))
    return cases


@cocotb.test()
@cocotb.parametrize(test_params=get_test_files())
async def test_config_sm(dut, test_params: tuple[Path, Path | None]):
    dut.ena.value = 1
    dut.rst_n.value = 0
    dut.qspi_data_in.value = 0
    dut.qspi_slave_interrupt.value = 0

    machine_code_file, answer_file = test_params
    cocotb.start_soon(generate_clock(dut))

    await dut.clk.rising_edge
    await ReadWrite()

    imem = read_instr_mem(machine_code_file)

    payload = [len(imem) >> 8, len(imem) & 0xFF] + imem + [0, 1, 0] + [0, 1, 0]
    payload *= 2
    print(f"Payload length: {len(payload)}")
    payload = [len(payload) >> 8, len(payload) & 0xFF] + payload
    print(
        f"Imem length: {len(imem)} ({hex(len(imem))})\nImem: {[hex(val) for val in imem]}"
    )

    await Timer(500, "ps")
    dut.rst_n.value = 1
    await dut.clk.rising_edge
    await Timer(500, "ps")
    dut.rst_n.value = 0
    for i in range(3):
        await dut.clk.rising_edge
    await Timer(500, "ps")
    await ReadWrite()
    dut.rst_n.value = 1

    cocotb.start_soon(qspi_slave(dut, payload))

    dut.qspi_slave_interrupt.value = 1
    for i in range(2):
        await dut.clk.rising_edge
    dut.qspi_slave_interrupt.value = 0

    for i in range(1000):
        await dut.clk.rising_edge

    assert False
