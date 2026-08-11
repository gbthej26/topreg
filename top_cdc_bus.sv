module top_cdc_bus #(
    parameter WIDTH = 32
)(
    input  logic             clk_dst,
    input  logic             rst_n,

    input  logic             valid_sync,

    input  logic [WIDTH-1:0] bus_async,
    output logic [WIDTH-1:0] bus_sync
);

    logic [WIDTH-1:0] bus_ff1;
    logic [WIDTH-1:0] bus_ff2;

    always_ff @(posedge clk_dst or negedge rst_n) begin

        if (!rst_n) begin
            bus_ff1  <= '0;
            bus_ff2  <= '0;
            bus_sync <= '0;
        end
        else begin
            bus_ff1 <= bus_async;
            bus_ff2 <= bus_ff1;

            if (valid_sync)
                bus_sync <= bus_ff2;
        end

    end

endmodule
