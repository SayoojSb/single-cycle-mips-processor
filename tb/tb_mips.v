`timescale 1ns/1ps
module tb_mips;
 reg clk=0, reset=1; wire [31:0] pc,instr,addr,wdata,rdata; wire we;
 integer errors=0, checks=0, i;
 mips cpu(clk,reset,pc,instr,addr,wdata,we,rdata);
 data_memory ram(clk,reset,we,addr,wdata,rdata);
 always #5 clk=~clk;
 task check; input [255:0] label; input [31:0] got,expected; begin
 checks=checks+1; if(got !== expected) begin errors=errors+1; $display("FAIL %0s got=%h expected=%h",label,got,expected); end
 else $display("PASS %0s = %h",label,got); end endtask
 task tick; begin @(posedge clk); #1; end endtask
 task init; begin
 reset=1; for(i=0;i<256;i=i+1) begin cpu.imem_inst.mem[i]=0; ram.mem[i]=0; end
 tick; @(negedge clk); reset=0; end endtask
 initial begin
 $dumpfile("results/mips.vcd"); $dumpvars(0,tb_mips);
 init; $readmemh("programs/test.hex",cpu.imem_inst.mem,0,23);
 repeat(24) tick;
 check("zero register",cpu.rf_inst.regs[0],0); check("addi positive",cpu.rf_inst.regs[1],5); check("addi negative",cpu.rf_inst.regs[2],32'hfffffffd);
 check("add",cpu.rf_inst.regs[3],2); check("sub",cpu.rf_inst.regs[4],8); check("and",cpu.rf_inst.regs[5],5); check("or",cpu.rf_inst.regs[6],32'hfffffffd); check("signed slt",cpu.rf_inst.regs[7],1);
 check("store",ram.mem[0],2); check("load",cpu.rf_inst.regs[8],2); check("taken branch",cpu.rf_inst.regs[9],42); check("skipped instructions",cpu.rf_inst.regs[10],0); check("not taken branch",cpu.rf_inst.regs[11],7); check("second store",ram.mem[1],7); check("jump loop pc",pc,72);
 // Program sums four preloaded words with a backward unconditional BEQ.
 @(negedge clk); init; $readmemh("programs/array_sum.hex",cpu.imem_inst.mem,0,10);
 ram.mem[0]=4; ram.mem[1]=7; ram.mem[2]=32'hfffffffe; ram.mem[3]=9;
 repeat(40) tick; check("array sum",ram.mem[4],18); check("loop count",cpu.rf_inst.regs[2],0); check("array jump pc",pc,40);
 // Invalid loads return zero and invalid stores do not change valid locations.
 @(negedge clk); init;
 cpu.imem_inst.mem[0]=32'h20010055; cpu.imem_inst.mem[1]=32'hac010001; cpu.imem_inst.mem[2]=32'h8c020001;
 cpu.imem_inst.mem[3]=32'h20030400; cpu.imem_inst.mem[4]=32'hac610000; cpu.imem_inst.mem[5]=32'h8c640000;
 cpu.imem_inst.mem[6]=32'hfc000000; cpu.imem_inst.mem[7]=32'h08000007;
 ram.mem[0]=32'h12345678; repeat(9) tick;
 check("unaligned read",cpu.rf_inst.regs[2],0); check("out-of-range read",cpu.rf_inst.regs[4],0); check("invalid writes ignored",ram.mem[0],32'h12345678); check("unsupported opcode no write",cpu.rf_inst.regs[1],85);
 // Reset clears architectural registers and PC while preserving RAM.
 @(negedge clk); reset=1; tick; check("reset pc",pc,0); check("reset register",cpu.rf_inst.regs[1],0); check("reset preserves memory",ram.mem[0],32'h12345678);
 $display("%0d checks, %0d failures",checks,errors); if(errors) $fatal(1,"verification failed"); $display("PASS: all checks completed"); $finish;
 end
endmodule
