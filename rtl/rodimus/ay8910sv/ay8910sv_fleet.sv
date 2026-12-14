// Copyright (C) 2026 Rodimus
// ay8910sv on the fleet master bus types (chip_pool_pkg::ay8910_i_t / ay8910_o_t; proposed in
// verify/pool_type_proposal.sv). Parameters as ay8910sv. Fields are assigned one by one (Quartus 17: no whole-struct
// outputs driven from a sub-instance).

module ay8910sv_fleet #(
    parameter int              TYPE       = 0,
    parameter bit              PORTA_PINS = 1'b0,
    parameter bit              PORTB_PINS = 1'b0,
    parameter bit              MIX3D      = 1'b0,
    parameter logic [767:0]    VOL_TAB    = 768'd0,
    parameter logic [1535:0]   ENV_TAB    = 1536'd0,
    parameter logic [17441:0]  TAB3D      = 17442'd0
) (
    input  logic                       clk,
    input  chip_pool_pkg::ay8910_i_t   i,
    output chip_pool_pkg::ay8910_o_t   o
);

logic        [7:0] dout, ioa_out, iob_out;
logic              ioa_wr, iob_wr, ioa_oe, iob_oe, sample;
logic   [2:0][4:0] ch_idx;
logic        [2:0] ch_env;
logic  [2:0][15:0] ch_val;
logic       [17:0] mix;

ay8910sv #(
    .TYPE(TYPE), .PORTA_PINS(PORTA_PINS), .PORTB_PINS(PORTB_PINS), .MIX3D(MIX3D),
    .VOL_TAB(VOL_TAB), .ENV_TAB(ENV_TAB), .TAB3D(TAB3D)
) psg (
    .clk(clk), .rst(i.rst), .cen(i.ce), .sel(i.sel),
    .bdir(i.bdir), .bc2(i.bc2), .bc1(i.bc1), .din(i.din), .dout(dout),
    .ioa_in(i.ioa_in), .iob_in(i.iob_in), .ioa_out(ioa_out), .iob_out(iob_out),
    .ioa_wr(ioa_wr), .iob_wr(iob_wr), .ioa_oe(ioa_oe), .iob_oe(iob_oe),
    .ch_idx(ch_idx), .ch_env(ch_env), .ch_val(ch_val), .mix(mix), .sample(sample)
);

assign o.dout    = dout;
assign o.ioa_out = ioa_out;
assign o.iob_out = iob_out;
assign o.ioa_wr  = ioa_wr;
assign o.iob_wr  = iob_wr;
assign o.ioa_oe  = ioa_oe;
assign o.iob_oe  = iob_oe;
assign o.ch_idx  = ch_idx;
assign o.ch_env  = ch_env;
assign o.ch_val  = ch_val;
assign o.mix     = mix;
assign o.sample  = sample;

endmodule
