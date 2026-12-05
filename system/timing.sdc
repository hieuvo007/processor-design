# rang buoc clock 50 MHz (chu ky 20 ns)
create_clock -name Clock -period 20.000 [get_ports {Clock}]
derive_clock_uncertainty
