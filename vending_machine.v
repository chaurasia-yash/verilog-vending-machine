module vending_machine (
    input clk,
    input reset,
    input coin_5_inserted,
    input coin_10_inserted,
    input item_in_stock,
    output reg dispense_item,
    output reg dispense_change_5,
    output reg dispense_change_10
);

parameter IDLE = 2'b00;
parameter VEND = 2'b01;
parameter RETURN = 2'b10;

reg [4:0] accumulated;

reg [1:0] current_state;
reg [1:0] next_state;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        current_state <= IDLE;
    end
    else begin
        current_state <= next_state;
    end
end

always @(posedge clk or posedge reset) begin
    if(reset) begin
        accumulated <= 5'd0;
    end
    else begin
        if(current_state == VEND || current_state == RETURN) begin
            accumulated <= 5'd0;
        end
        else if(coin_5_inserted) begin
            accumulated <= accumulated + 5;
        end
        else if(coin_10_inserted) begin
            accumulated <= accumulated + 10;
        end
    end
end

always @(*) begin
    next_state = current_state;
    dispense_item = 1'b0;
    dispense_change_5 = 1'b0;
    dispense_change_10 = 1'b0;

    case (current_state)
        IDLE: begin
            if(accumulated >= 15) begin
                if(item_in_stock) begin
                    next_state = VEND;
                end
                else begin
                    next_state = RETURN;
                end
            end
        end

        VEND: begin
            dispense_item = 1'b1;

            case (accumulated)
                15: ;
                20: dispense_change_5 = 1'b1;
                25: dispense_change_10 = 1'b1;
            endcase

            next_state = IDLE;
        end

        RETURN: begin            
            case (accumulated)
                5: dispense_change_5 = 1'b1;
                10: dispense_change_10 = 1'b1;
                15: {dispense_change_10, dispense_change_5} = 2'b11;
                20: dispense_change_10 = 1'b1;
            endcase

            next_state = IDLE;
        end
    endcase
end
    
endmodule