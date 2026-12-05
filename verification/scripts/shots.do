# 4 khung zoom waveform cho bao cao (tong mo phong 2631 ns)

# Reset, Run=0, Run_sync tre 2 clk, mvi R1, mvi R2, mv R3
proc shot1 {} {
    wave zoom range 0ns 490ns
}

# Cum ALU va re nhanh co dieu kien: add R3, mvnz (G!=0), sub R1 (G=0), mvnz (G==0)
proc shot2 {} {
    wave zoom range 460ns 890ns
}

# Cum RAM/LEDs va giai ma A8A7: st/ld 0x40, st LEDs 0x080, vung cam 0x100, opcode 111
proc shot3 {} {
    wave zoom range 870ns 1810ns
}

# Vong lap nhay PC (R7 = 0x18) tang LEDs lien tuc: 8 -> 9 -> 10
proc shot4 {} {
    wave zoom range 1790ns 2631ns
}

echo "Loaded shots.do: go shot1, shot2, shot3, shot4 de zoom waveform"
