`timescale 1ns/1ps

module imem #(parameter IMEM_FILE = "")(
    input  wire [31:0] addr,
    output wire [31:0] instr
);
    reg [31:0] mem[0:255];
    initial if (IMEM_FILE != "") $readmemh(IMEM_FILE, mem);
    assign instr = mem[addr[9:2]];
endmodule
