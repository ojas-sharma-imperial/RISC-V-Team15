module cache (
    input logic         clk,
    input logic         rst,
    input logic         wen,
    input logic [31:0]  address,
    input logic [31:0]  data_in,
    output logic        hit,
    output logic [31:0] data_out
);

localparam SPACIAL_LOCALITY_BITS = 2;
localparam SETS_BITS = 3;

logic [1:0] byte_offset; // intraword offset
logic [SPACIAL_LOCALITY_BITS-1:0] block_offset; // number of contiguous blocks per set
logic [SETS_BITS-1:0] set; // number of sets
logic [29-SETS_BITS-SPACIAL_LOCALITY_BITS:0] tag;

logic cache_valid [2**SETS_BITS-1:0][1:0]; // valid bit per set and way
logic cache_dirty [2**SETS_BITS-1:0][1:0]; // dirty bit per set and way
logic cache_oldest [2**SETS_BITS-1:0]; // which way is oldest per set
logic [29-SETS_BITS-SPACIAL_LOCALITY_BITS:0] cache_tag [2**SETS_BITS-1:0][1:0];

logic [31:0] way_0_cache [0:2**SPACIAL_LOCALITY_BITS-1][0:2**SETS_BITS-1];
logic [31:0] way_1_cache [0:2**SPACIAL_LOCALITY_BITS-1][0:2**SETS_BITS-1];

always_comb begin : signal_decomposition
    byte_offset = address[1:0];
    block_offset = address[SPACIAL_LOCALITY_BITS+1:2];
    set = address[SETS_BITS+SPACIAL_LOCALITY_BITS+1:SPACIAL_LOCALITY_BITS+2];
    tag = address[31:SETS_BITS+SPACIAL_LOCALITY_BITS+2];
end

always_comb begin : hit_detection
    hit = 1'b0;
    data_out = 32'b0;

    if ((tag == cache_tag[set][0]) && cache_valid[set][0]) begin // way 0 READ hit
        hit = 1'b1;
        data_out = way_0_cache[block_offset][set];
    end else if ((tag == cache_tag[set][1]) && cache_valid[set][1]) begin // way 1 READ hit
        hit = 1'b1;
        data_out = way_1_cache[block_offset][set];
    end else begin // READ miss
        hit = 1'b0;
        data_out = 32'b0;
    end
end

always_ff @(posedge clk) begin
    if (rst) begin
        for (int w=0; w<2; w++) begin
            cache_oldest[w] <= 1'b0;
            for (int s=0; s<2**SETS_BITS; s++) begin
                cache_valid[s][w] <= 1'b0;
                cache_dirty[s][w] <= 1'b0;
            end
        end
    end else if (wen) begin
        if ((tag == cache_tag[set][0]) && cache_valid[set][0]) begin // way 0 WRITE hit
            cache_dirty[set][0] <= 1'b1;
        end else if ((tag == cache_tag[set][1]) && cache_valid[set][1]) begin // way 1 WRITE hit
            cache_dirty[set][1] <= 1'b1;
        end else begin // WRITE miss
            if (cache_valid[set][0] && cache_valid[set][1]) begin // cache full, evict LRU way
            end else begin // fill in empty way
                if (!cache_valid[set][0]) begin // fill way 0 (default if both empty)
                    
                end else begin // fill way 1
                end
            end
        end
    end
end

endmodule
