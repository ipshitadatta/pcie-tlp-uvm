import tlp_pkg::*;

module tag_manager (
  input  logic       clk,
  input  logic       rst_n,

  input  logic       alloc_valid,
  input  logic [7:0] alloc_tag,

  input  logic       free_valid,
  input  logic [7:0] free_tag,

  output logic       tag_available,
  output logic       tag_duplicate,
  output logic       tag_free_invalid,
  output logic [7:0] outstanding_count
);

  logic [MAX_TAGS-1:0] tag_in_flight;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      tag_in_flight <= {MAX_TAGS{1'b0}};
    end else begin
      if (alloc_valid && !tag_in_flight[alloc_tag])
        tag_in_flight[alloc_tag] <= 1'b1;
      if (free_valid && tag_in_flight[free_tag])
        tag_in_flight[free_tag] <= 1'b0;
    end
  end

  assign tag_available    = !tag_in_flight[alloc_tag];
  assign tag_duplicate    =  alloc_valid &&  tag_in_flight[alloc_tag];
  assign tag_free_invalid =  free_valid  && !tag_in_flight[free_tag];

  always_comb begin
    outstanding_count = 8'b0;
    for (int i = 0; i < MAX_TAGS; i++)
      outstanding_count = outstanding_count + tag_in_flight[i];
  end

endmodule
