
module register_file(
  input [4:0] RA1, RA2, WA,
  input [31:0] WD,
  input W, clk, reset,
  output [31:0] RD1, RD2
);
  
  reg [31:0] registers[31:0];
  
  assign RD1 = (reset==1'b0) ? (32'b0) : (registers[RA1]);
  assign RD2 = (reset==1'b0) ? (32'b0) : (registers[RA2]);

  always @(posedge clk) begin
    if(W) begin
      registers[WA] <= WD;
    end
  end
  
endmodule


module data_memory(
    input [31:0] address,
    input [31:0] write_data,
    input mem_read, clk,
    input mem_write,
    output [31:0] read_data
    );
    reg [31:0] Memory [1023:0];
    assign read_data = (mem_read)? Memory[address[31:2]] : 32'h00000000;
    always @(posedge clk) begin
        if (mem_write) begin
            Memory[address[31:2]] <= write_data;
        end
    end
    
endmodule