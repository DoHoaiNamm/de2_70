// --------------------------------------------------------------------
// Tên file: sobel_filter.v
// Chức năng: Dò biên Nhị phân (Binary Edge Detection)
// Tạo hiệu ứng nét trắng trên nền đen rõ ràng.
// --------------------------------------------------------------------
module sobel_filter (
    input             clk,
    input             reset_n,
    input             enable_read, 
    
    // Đầu vào
    input      [9:0]  in_r,
    input      [9:0]  in_g,
    input      [9:0]  in_b,
    
    // Đầu ra
    output reg [9:0]  out_r,
    output reg [9:0]  out_g,
    output reg [9:0]  out_b
);

    // ============================================================
    // 1. CÀI ĐẶT ĐỘ NHẠY (SENSITIVITY)
    // ============================================================
    // Giá trị này càng NHỎ thì càng bắt được nhiều chi tiết (nhiễu hơn)
    // Giá trị này càng LỚN thì chỉ bắt được các nét chính (sạch hơn)
    // Bạn hãy thử thay đổi số này: 50, 100, 150...
    parameter SENSITIVITY = 10'd80; 


    // ============================================================
    // 2. CHUYỂN ẢNH XÁM
    // ============================================================
    wire [11:0] gray_sum = in_r + {in_g, 1'b0} + in_b; // R + 2G + B
    wire [9:0]  gray = gray_sum[11:2]; // Chia 4


    // ============================================================
    // 3. LINE BUFFER (BỘ NHỚ DÒNG)
    // ============================================================
    // Dùng để lưu 1 dòng video (640 pixel) để so sánh dọc
    reg [9:0] line_buffer [0:639]; 
    reg [9:0] wr_ptr;
    
    reg [9:0] pixel_up;   // Pixel dòng trên
    reg [9:0] pixel_left; // Pixel bên trái
    
    reg [9:0] diff_x;     // Độ lệch ngang
    reg [9:0] diff_y;     // Độ lệch dọc
    reg [11:0] total_edge; // Tổng độ lệch (dùng 12 bit để tránh tràn)


    // ============================================================
    // 4. LOGIC XỬ LÝ
    // ============================================================
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            out_r <= 0; out_g <= 0; out_b <= 0;
            wr_ptr <= 0;
            pixel_left <= 0;
        end 
        else begin
            if (enable_read) begin
                // --- A. Đọc/Ghi RAM ---
                pixel_up <= line_buffer[wr_ptr]; // Đọc pixel cũ (dòng trên)
                line_buffer[wr_ptr] <= gray;     // Ghi pixel mới (dòng hiện tại)
                
                // Tăng địa chỉ RAM
                if (wr_ptr == 639) wr_ptr <= 0;
                else wr_ptr <= wr_ptr + 1;

                // --- B. Tính Toán Độ Lệch (Gradient) ---
                // Lệch Ngang: |Hiện tại - Trái|
                if (gray > pixel_left) diff_x = gray - pixel_left;
                else diff_x = pixel_left - gray;
                
                // Lệch Dọc: |Hiện tại - Trên|
                if (gray > pixel_up) diff_y = gray - pixel_up;
                else diff_y = pixel_up - gray;

                // Tổng hợp và NHÂN 4 để tăng độ tương phản
                // (Dịch trái 2 bit tương đương nhân 4)
                total_edge = (diff_x + diff_y) << 2; 

                // --- C. Cắt Ngưỡng (Thresholding) ---
                // Đây là bước quan trọng để tạo hiệu ứng đen/trắng rõ ràng
                if (total_edge > SENSITIVITY) begin
                    // Nếu là cạnh -> Hiển thị TRẮNG
                    out_r <= 10'd1023;
                    out_g <= 10'd1023;
                    out_b <= 10'd1023;
                end else begin
                    // Nếu là nền -> Hiển thị ĐEN
                    out_r <= 10'd0;
                    out_g <= 10'd0;
                    out_b <= 10'd0;
                end

                // Cập nhật pixel trái cho vòng lặp sau
                pixel_left <= gray;
            end
            else begin
                // Khi hết dòng quét (Blanking)
                wr_ptr <= 0;
                out_r <= 0; out_g <= 0; out_b <= 0;
                pixel_left <= 0; // Reset pixel trái để tránh vệt sọc đầu dòng
            end
        end
    end

endmodule