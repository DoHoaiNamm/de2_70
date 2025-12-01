// --------------------------------------------------------------------
// Tên file: threshold_filter.v
// Chức năng: Bộ lọc Ngưỡng (Threshold Filter)
// Biến hình ảnh thành Đen/Trắng dựa trên độ sáng.
// --------------------------------------------------------------------
module threshold_filter (
    input             clk,
    input             reset_n,
    
    // Dữ liệu đầu vào (10-bit)
    input      [9:0]  in_r,
    input      [9:0]  in_g,
    input      [9:0]  in_b,
    
    // Dữ liệu đầu ra (10-bit)
    output reg [9:0]  out_r,
    output reg [9:0]  out_g,
    output reg [9:0]  out_b
);
    
    // Biến chứa tổng độ sáng (10+10+10 bit cần 12 bit để chứa)
    reg [11:0] sum_rgb;
    
    // ĐẶT NGƯỠNG Ở ĐÂY:
    // Max độ sáng (R+G+B) là 1023*3 = 3069.
    // Chọn mức giữa là 1500.
    // (Bạn có thể chỉnh số này để đổi độ nhạy sáng/tối)
    parameter THRESHOLD_VALUE = 12'd1500;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            out_r <= 0;
            out_g <= 0;
            out_b <= 0;
        end 
        else begin
            // Bước 1: Tính tổng độ sáng của pixel hiện tại
            // (Cách đơn giản nhất để ước lượng độ sáng là cộng R+G+B)
            sum_rgb = in_r + in_g + in_b;
            
            // Bước 2: So sánh với Ngưỡng
            if (sum_rgb > THRESHOLD_VALUE) begin
                // Nếu sáng hơn ngưỡng -> Gán thành TRẮNG (Max 1023)
                out_r <= 10'd1023;
                out_g <= 10'd1023;
                out_b <= 10'd1023;
            end 
            else begin
                // Nếu tối hơn ngưỡng -> Gán thành ĐEN (0)
                out_r <= 10'd0;
                out_g <= 10'd0;
                out_b <= 10'd0;
            end
        end
    end

endmodule