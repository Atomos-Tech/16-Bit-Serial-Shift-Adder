module serial_adder #(parameter N = 16)(
    input wire clk,
    input wire reset,
    input wire start,
    input wire [N-1:0] A,
    input wire [N-1:0] B,
    output reg [N:0] SUM,
    output reg done
);
    reg [N-1:0] a_reg, b_reg;
    reg [N:0] sum_reg;
    reg carry;
    reg [4:0] count;
    reg busy;
    reg sbit;
    reg nextcarry;
    reg [N:0] final_result;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            a_reg <= 0;
            b_reg <= 0;
            sum_reg <= 0;
            carry <= 0;
            count <= 0;
            SUM <= 0;
            done <= 0;
            busy <= 0;
        end else begin
            done <= 0;
            if (start && !busy) begin
                a_reg <= A;
                b_reg <= B;
                sum_reg <= 0;
                carry <= 0;
                count <= 0;
                SUM <= 0;
                done <= 0;
                busy <= 1;
            end else if (busy) begin
                sbit = a_reg[0] ^ b_reg[0] ^ carry;
                nextcarry = (a_reg[0] & b_reg[0]) | (a_reg[0] & carry) | (b_reg[0] & carry);
                final_result = sum_reg;
                final_result[count] = sbit;
                if (count == N-1) begin
                    final_result[N] = nextcarry;
                    SUM <= final_result;
                    done <= 1;
                    busy <= 0;
                end
                sum_reg <= final_result;
                carry <= nextcarry;
                a_reg <= a_reg >> 1;
                b_reg <= b_reg >> 1;
                count <= count + 1;
            end
        end
    end
endmodule
