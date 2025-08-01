`timescale 1ns/1ps

module vending_machine_tb;

reg clk_tb;
reg reset_tb;
reg coin_5_inserted_tb;
reg coin_10_inserted_tb;
reg item_in_stock_tb;
wire dispense_item_tb;
wire dispense_change_5_tb;
wire dispense_change_10_tb;
wire [4:0] acc = dut.accumulated;

vending_machine dut(
    .clk(clk_tb),
    .reset(reset_tb),
    .coin_5_inserted(coin_5_inserted_tb),
    .coin_10_inserted(coin_10_inserted_tb),
    .item_in_stock(item_in_stock_tb),
    .dispense_item(dispense_item_tb),
    .dispense_change_5(dispense_change_5_tb),
    .dispense_change_10(dispense_change_10_tb)
);

initial begin
    clk_tb = 1'b0;
end

always #5 clk_tb = ~clk_tb;

initial begin
    $dumpfile("vending_machine.vcd");
    $dumpvars(0, vending_machine_tb);

    $monitor("Time: %0t, Reset: %b | Coin 5: %b, Coin 10: %b, Item in stock: %b | Accumulated: %b | Dispense item: %b, Dispense 5: %b, Dispense 10: %b",
        $time, reset_tb, coin_5_inserted_tb, coin_10_inserted_tb, item_in_stock_tb, acc, dispense_item_tb, dispense_change_5_tb, dispense_change_10_tb);

    reset_tb = 1'b1;
    coin_5_inserted_tb = 1'b0;
    coin_10_inserted_tb = 1'b0;
    item_in_stock_tb = 1'b1;
    #20;

    reset_tb = 1'b0;
    #10;

    $display("--- Test 1: Insert 10, then 5. Expect VEND ---");
    coin_10_inserted_tb = 1'b1; #10; coin_10_inserted_tb = 1'b0;
    coin_5_inserted_tb = 1'b1; #10; coin_5_inserted_tb = 1'b0;
    #20;

    $display("--- Test 2: Insert 10, then 10. Expect VEND and change 5 ---");
    coin_10_inserted_tb = 1'b1; #10; coin_10_inserted_tb = 1'b0;
    coin_10_inserted_tb = 1'b1; #10; coin_10_inserted_tb = 1'b0;
    #20;

    $display("--- Test 3: Insert 5, then 10 but item out of stock. Expect RETURN ---");
    item_in_stock_tb = 1'b0;
    coin_5_inserted_tb = 1'b1; #10; coin_5_inserted_tb = 1'b0;
    coin_10_inserted_tb = 1'b1; #10; coin_10_inserted_tb = 1'b0;
    #20;

    $finish;

end

endmodule