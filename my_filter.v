// --------------------------------------------------------------------
// Module: my_filter
// Chức năng: Đảo màu (Invert)
// --------------------------------------------------------------------
module my_filter (
    input             clk,       // Clock 27MHz từ hệ thống
    input             reset_n,   // Reset tích cực thấp
    
    // Dữ liệu đầu vào (từ module YCbCr2RGB)
    input      [9:0]  in_r,
    input      [9:0]  in_g,
    input      [9:0]  in_b,
    
    // Dữ liệu đầu ra (đã qua xử lý)
    output reg [9:0]  out_r,
    output reg [9:0]  out_g,
    output reg [9:0]  out_b
);

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            // Khi reset, tắt màn hình (đen)
            out_r <= 10'd0;
            out_g <= 10'd0;
            out_b <= 10'd0;
        end 
        else begin
            // PHÉP TOÁN LỌC: ĐẢO MÀU
            // Bo DE2-70 dùng màu 10-bit (0 đến 1023)
            // Phép toán: 1023 trừ đi giá trị hiện tại
            out_r <= 10'd1023 - in_r;
            out_g <= 10'd1023 - in_g;
            out_b <= 10'd1023 - in_b;
        end
    end

endmodule