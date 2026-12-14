//============================================================================
//  Dragon's Lair / Space Ace (US set) top-level game module
//  Copyright (C) 2026 Rodimus
//  Based on MAME dlair.cpp
//  Thin wrapper around DragonsLair_CPU (which now contains the Z80, AY-3-8910,
//  work RAM, program ROM, the LaserDisc HLE, the LED latches and the periodic
//  IRQ0).  There is no separate sound board — the AY is driven directly from
//  the main Z80 inside DragonsLair_CPU. No video output of its own — all game
//  video is on the LaserDisc, decoded/composited in the top file (rtl/video/).
//============================================================================

module DragonsLair
#(
    // core clock rate, from CORE_CLK_HZ in Arcade-LaserdiscGames.sv.
    // Passed straight through to DragonsLair_CPU -> ldp_top -> ldp_transport.
    parameter [31:0] CLK_HZ = 32'd80_000_000
)
(
    input                reset,       // active LOW
    input                clk_sys,

    // Player inputs (active HIGH)
    input          [7:0] p1,          // {skill3,skill2,skill1, btn1, right, left, down, up}
    input          [3:0] cab,         // {coin2, coin1, start2, start1}

    // Option switches: dsw[7:0]=DSW1 (AY port A), dsw[15:8]=DSW2 (AY port B)
    input         [15:0] dsw,

    // Board select: 0 = Dragon's Lair / Space Ace, 1 = Thayer's Quest
    input                is_thayers,
    // Set for Space Ace: its ROM selects the LD player on a different DIP bit than DL's.
    input                is_spaceace,
    // MRA LD player override: 0 = DIP decides, 1 = LD-V1000, 2 = PR-7820
    input          [1:0] ld_player,

    // Audio
    output signed [15:0] sound_l,
    output signed [15:0] sound_r,

    // ---- shared program ROM ----
    output        [15:0] rom_addr,
    input          [7:0] rom_data,

    // ROM loading
    input         [24:0] ioctl_addr,
    input          [7:0] ioctl_data,
    input                ioctl_wr,
    input          [7:0] ioctl_index,

    // Thayer's Quest 40-key panel matrix (10 rows x 4), active HIGH.
    input         [39:0] tq_keys,

    input                pause,
    input                disc_hold,   // video path priming -> freeze disc motion

    output        [63:0] led_digits_o,
    output         [1:0] skill_o,     // Space Ace skill level for the LED band
    output               dbg_led,
    output         [7:0] dbg_ld_status,
    output               dbg_d0_seen,
    output        [19:0] dbg_seek_digits,
    output               ld_search_cmd_o, // Z80's CMD_SEARCH accepted (1-cyc)
    output               ld_play_end_o,   // playback stopped (1-cyc)
    output        [16:0] ld_frame_o,   // LD disc frame -> streamer
    output               ld_playing_o,  // LD playing flag -> streamer audio gate
    // MRA-tunable post-seek tail drain (index 1, byte 1). 0 = instant flush.
    input          [3:0] post_seek_frames,
    input                disc_2997,   // .dlv encode rate -> LD transport

    // ---- shared chip pool (Arcade-LaserdiscGames.sv), straight through to the CPU board ----
    output chip_pool_pkg::z80w_i_t z80w_0_i,
    input  chip_pool_pkg::z80w_o_t z80w_0_o,
    output chip_pool_pkg::ldp_i_t  ldp_0_i,
    input  chip_pool_pkg::ldp_o_t  ldp_0_o,
    output chip_pool_pkg::ay8910_i_t ay_0_i,
    input  chip_pool_pkg::ay8910_o_t ay_0_o,
    output chip_pool_pkg::ram_i_t  ram0_i,
    input  chip_pool_pkg::ram_o_t  ram0_o,
    output chip_pool_pkg::t400_i_t t400_0_i,
    input  chip_pool_pkg::t400_o_t t400_0_o
);

//------------------------------------------------------- ROM Selector --------------------------------------------------------//

// Main CPU program ROMs = ioctl index 0, loaded contiguously 0x0000-0x9FFF.
wire rom_cs     = (ioctl_index == 8'd0);
// Thayer's COP421 program ROM = ioctl index 2 (MRA <rom index="2">, tq_cop.bin).
wire cop_rom_cs = (ioctl_index == 8'd2);

//------------------------------------------------------- CPU Board -----------------------------------------------------------//

wire signed [15:0] snd;

DragonsLair_CPU #(.CLK_HZ(CLK_HZ)) cpu_board   // thread the core clock down
(
    .reset(reset),
    .clk_sys(clk_sys),

    .p1(p1),
    .cab(cab),
    .dsw(dsw),
    .is_thayers(is_thayers),
    .is_spaceace(is_spaceace),
    .ld_player(ld_player),

    .sound(snd),

    .rom_addr(rom_addr),
    .rom_data(rom_data),

    .rom_cs_i(rom_cs),
    .cop_rom_cs_i(cop_rom_cs),
    .ioctl_addr(ioctl_addr),
    .ioctl_data(ioctl_data),
    .ioctl_wr(ioctl_wr),

    .tq_keys(tq_keys),

    .pause(pause),
    .disc_hold(disc_hold),

    .led_digits_o(led_digits_o),
    .skill_o(skill_o),
    .dbg_led(dbg_led),
    .dbg_ld_status(dbg_ld_status),
    .dbg_d0_seen(dbg_d0_seen),
    .dbg_seek_digits(dbg_seek_digits),
    .search_cmd_o(ld_search_cmd_o),
    .play_end_o(ld_play_end_o),
    .ld_frame_o(ld_frame_o),
    .ld_playing_o(ld_playing_o),
    .post_seek_frames(post_seek_frames),
    .disc_2997(disc_2997),

    .z80w_0_i(z80w_0_i), .z80w_0_o(z80w_0_o),
    .ldp_0_i(ldp_0_i),   .ldp_0_o(ldp_0_o),
    .ay_0_i(ay_0_i),     .ay_0_o(ay_0_o),
    .ram0_i(ram0_i),     .ram0_o(ram0_o),
    .t400_0_i(t400_0_i), .t400_0_o(t400_0_o)
);

// Mono -> stereo
assign sound_l = snd;
assign sound_r = snd;

endmodule
