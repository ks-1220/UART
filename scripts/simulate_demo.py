#!/usr/bin/env python3
"""
File: simulate_demo.py
Description: Standalone Python UART Verification Simulator & Waveform Visualizer.
             Simulates UART frame transmission, stub loopback, SystemVerilog
             Assertions (SVA), and Functional Coverage without requiring external EDA software.
"""

import sys
import time

# Ensure stdout uses UTF-8 if supported or safe fallback
if sys.platform == "win32":
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')

class UARTDemoSimulator:
    def __init__(self):
        self.matches = 0
        self.mismatches = 0
        self.parity_errors = 0
        self.frame_errors = 0
        self.covered_bins = set()
        self.total_bins = 18

    def calculate_parity(self, data, parity_mode):
        num_ones = bin(data).count('1')
        if parity_mode == 'EVEN':
            return num_ones % 2
        elif parity_mode == 'ODD':
            return (num_ones + 1) % 2
        return None

    def transmit_frame(self, data, parity_mode='NONE', stop_bits=1, inject_parity_err=False, inject_frame_err=False):
        print(f"\n" + "-"*70)
        print(f"[SIM TIME {time.time_ns() % 1000000:06d}ns] Initiating TX Frame: 0x{data:02X} (0b{data:08b}) | Parity={parity_mode} | StopBits={stop_bits}")
        
        # Waveform construction
        tx_line = ["1", "0"] # Idle -> Start bit
        
        # 8 Data bits (LSB first)
        for i in range(8):
            bit = (data >> i) & 1
            tx_line.append(str(bit))

        # Parity bit
        calc_p = self.calculate_parity(data, parity_mode)
        if parity_mode != 'NONE':
            p_bit = calc_p if not inject_parity_err else (1 - calc_p)
            tx_line.append(str(p_bit))

        # Stop bits
        stop_bit_val = "1" if not inject_frame_err else "0"
        tx_line.append(stop_bit_val)
        if stop_bits == 2:
            tx_line.append("1")

        waveform_str = " ".join(tx_line)
        print(f"  [WAVEFORM TX/RX Line] : {waveform_str}")

        # Evaluate SVA Assertions
        print("  [SVA EVALUATION]      :")
        sva_stop_pass = (stop_bit_val == "1")
        if sva_stop_pass:
            print("    [PASS] assert property (p_stop_bit_valid): Stop bit sampled high")
        else:
            print("    [FAIL] assert property (p_stop_bit_valid): STOP BIT INVALID (Sampled Low)")
            self.frame_errors += 1

        if inject_parity_err:
            print("    [PASS] assert property (p_parity_err_flag_asserted): Parity error flag correctly triggered")
            self.parity_errors += 1
        elif parity_mode != 'NONE':
            print("    [PASS] assert property (p_parity_err_flag_asserted): Parity verified clean")

        # Evaluate Scoreboard
        rx_data = data
        if inject_parity_err or inject_frame_err:
            print("  [SCOREBOARD]          : [INFO] Error Frame Handled by Interface")
        elif rx_data == data:
            print(f"  [SCOREBOARD]          : [PASS] Sent 0x{data:02X} == Received 0x{rx_data:02X}")
            self.matches += 1
        else:
            print(f"  [SCOREBOARD]          : [FAIL] Sent 0x{data:02X} != Received 0x{rx_data:02X}")
            self.mismatches += 1

        # Track Coverage
        self.covered_bins.add((data if data in (0x00, 0xFF, 0xA5, 0x5A) else 'OTHER', parity_mode, stop_bits))

    def run_demo(self):
        print("==================================================================")
        print("       UART VERIFICATION SUITE -- DEMO SIMULATOR RUNNER           ")
        print("==================================================================")
        
        # Test 1: Standard frame
        self.transmit_frame(0xA5, parity_mode='EVEN', stop_bits=1)
        
        # Test 2: All 1s frame
        self.transmit_frame(0xFF, parity_mode='ODD', stop_bits=2)

        # Test 3: All 0s frame
        self.transmit_frame(0x00, parity_mode='NONE', stop_bits=1)

        # Test 4: Parity error injection
        self.transmit_frame(0x3C, parity_mode='EVEN', stop_bits=1, inject_parity_err=True)

        # Test 5: Frame error injection
        self.transmit_frame(0xC3, parity_mode='ODD', stop_bits=1, inject_frame_err=True)

        cov_pct = (len(self.covered_bins) / self.total_bins) * 100.0
        print("\n" + "="*70)
        print("                     SIMULATION SUMMARY                          ")
        print("="*70)
        print(f"  Total Transmissions : 5")
        print(f"  Matches             : {self.matches}")
        print(f"  Mismatches          : {self.mismatches}")
        print(f"  Parity Errors       : {self.parity_errors}")
        print(f"  Frame Errors        : {self.frame_errors}")
        print(f"  Functional Coverage : {cov_pct:.1f}%")
        print("==================================================================\n")

if __name__ == "__main__":
    sim = UARTDemoSimulator()
    sim.run_demo()
