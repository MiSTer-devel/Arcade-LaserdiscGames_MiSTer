//============================================================================
//
//  dc_block.sv - first-order DC blocker for audio
//  Copyright (C) 2026 Rodimus
//
//  Permission is hereby granted, free of charge, to any person obtaining a
//  copy of this software and associated documentation files (the "Software"),
//  to deal in the Software without restriction, including without limitation
//  the rights to use, copy, modify, merge, publish, distribute, sublicense,
//  and/or sell copies of the Software, and to permit persons to whom the
//  Software is furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
//  DEALINGS IN THE SOFTWARE.
//
//============================================================================

// First-order DC blocker: dout = din - dc, where dc follows din with weight 2^-K per cen tick
// (dc += (din - dc) / 2^K). Corner = f(cen) / (2 pi 2^K); K = 15 at clk / 1024 is well under 1 Hz.
// Leaky integrator; cen sets the time base (corner = f(cen) / (2 pi 2^K)). UNS = 1: din is unsigned (a chip's 0..max
// output or a sum of them), the estimate starts at 0 of that range; dout is always signed.
module dc_block #(
    parameter int DW = 16,
    parameter int K  = 15,
    parameter bit UNS = 1'b0
)(
    input  logic                 clk,
    input  logic                 cen,
    input  logic                 rst,
    input  logic signed [DW-1:0] din,
    output logic signed [DW-1:0] dout
);
    localparam int AW = DW + K + 1;                        // accumulator: DW + 2 integer bits, K fraction bits
    localparam logic signed [DW+1:0] MAXV = (2 ** (DW - 1)) - 1;
    localparam logic signed [DW+1:0] MINV = -MAXV;

    logic signed [AW-1:0] dc = '0;                         // DC estimate
    wire  signed [DW+1:0] xi = UNS ? $signed({2'b00, din}) : $signed({{2{din[DW-1]}}, din});
    wire  signed [DW+1:0] x  = xi - $signed(dc[AW-1:K]);   // din minus the estimate's integer part
    wire  signed [AW-1:0] xe = {{(AW-DW-2){x[DW+1]}}, x};  // x sign-extended to the accumulator

    always_ff @(posedge clk) begin
        if (rst)      dc <= '0;
        else if (cen) dc <= dc + xe;
    end

    assign dout = (x > MAXV) ? MAXV[DW-1:0] : (x < MINV) ? MINV[DW-1:0] : x[DW-1:0];
endmodule
