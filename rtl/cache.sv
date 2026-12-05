module cache (
    input logic         clk,
    input logic         rst,
    input logic         wen,
    input logic [2:0]   funct3,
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
        for (int s=0; s<2**SETS_BITS; s++) begin
            cache_oldest[s] <= 1'b0;
            for (int w=0; w<2; w++) begin
                cache_valid[s][w] <= 1'b0;
                cache_dirty[s][w] <= 1'b0;
            end
        end
    end else if (wen) begin // attempt to write to cache
        if ((tag == cache_tag[set][0]) && cache_valid[set][0]) begin // way 0 WRITE hit; tag found in way 0
            cache_dirty[set][0] <= 1'b1;
            cache_oldest[set] <= 1'b1;
            case (funct3) // storing operations
                3'b000: begin // SB
                    case (byte_offset)
                        2'b00: way_0_cache[block_offset][set][7:0] <= data_in[7:0];
                        2'b01: way_0_cache[block_offset][set][15:8] <= data_in[7:0];
                        2'b10: way_0_cache[block_offset][set][23:16] <= data_in[7:0];
                        2'b11: way_0_cache[block_offset][set][31:24] <= data_in[7:0];
                        default: begin end// all cases covered
                    endcase
                end
                3'b001: begin // SH
                    case (byte_offset)
                        2'b00: way_0_cache[block_offset][set][15:0] <= data_in[15:0];
                        2'b10: way_0_cache[block_offset][set][31:16] <= data_in[15:0];
                        default: begin end // misaligned store!
                    endcase
                end
                3'b010: begin // SW
                    way_0_cache[block_offset][set] <= data_in;
                end
                default: begin
                    way_0_cache[block_offset][set] <= data_in;
                end
            endcase
        end else if ((tag == cache_tag[set][1]) && cache_valid[set][1]) begin // way 1 WRITE hit; tag found in way 1
            cache_dirty[set][1] <= 1'b1;
            cache_oldest[set] <= 1'b0;
            case (funct3) // storing operations
                3'b000: begin // SB
                    case (byte_offset)
                        2'b00: way_1_cache[block_offset][set][7:0] <= data_in[7:0];
                        2'b01: way_1_cache[block_offset][set][15:8] <= data_in[7:0];
                        2'b10: way_1_cache[block_offset][set][23:16] <= data_in[7:0];
                        2'b11: way_1_cache[block_offset][set][31:24] <= data_in[7:0];
                        default: begin end// all cases covered
                    endcase
                end
                3'b001: begin // SH
                    case (byte_offset)
                        2'b00: way_1_cache[block_offset][set][15:0] <= data_in[15:0];
                        2'b10: way_1_cache[block_offset][set][31:16] <= data_in[15:0];
                        default: begin end // misaligned store!
                    endcase
                end
                3'b010: begin // SW
                    way_1_cache[block_offset][set] <= data_in;
                end
                default: begin
                    way_1_cache[block_offset][set] <= data_in;
                end
            endcase
        end else begin // WRITE miss, must load; tag not found in either way
            if (cache_valid[set][0] && cache_valid[set][1]) begin // cache full, evict LRU way
                // evict functions
            end else begin // fill in empty way
                if (!cache_valid[set][0]) begin // fill way 0 (default if both empty)
                    cache_valid[set][0] <= 1'b1;
                    cache_dirty[set][0] <= 1'b0;
                    cache_oldest[set] <= 1'b1;
                    cache_tag[set][0] <= tag;
                    
                end else begin // fill way 1
                    cache_valid[set][1] <= 1'b1;
                    cache_dirty[set][1] <= 1'b0;
                    cache_oldest[set] <= 1'b0;
                    cache_tag[set][1] <= tag;
                    
                end
            end
        end
    end
end

logic [31:0] ram_read;
logic ram_wen;

logic [127:0] ram_page_read;
logic [127:0] ram_page_write;
logic ram_page_wen;

ram ram_inst (
    .clk (clk),
    .wen (ram_wen),
    .store_funct3 (funct3),
    .address (address),
    .write_data (data_in),
    .read_data (ram_read),
    .page_wen (ram_page_wen),
    .page_write_data (ram_page_write),
    .page_read_data (ram_page_read)
);

endmodule
