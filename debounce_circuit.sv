module debounce (
    input wire clk,rst,
    input wire sw,
    output reg debounced_out
);
localparam integer max_count = 25; //25 cycles
wire m_tick;
reg [5:0] count;

//states instantiation
typedef enum logic [2:0] {
    zero    = 3'b000,
    wait1_1 = 3'b001,
    wait1_2 = 3'b010,
    wait1_3 = 3'b011,
    one     = 3'b100,
    wait0_1 = 3'b101,
    wait0_2 = 3'b110,
    wait0_3 = 3'b111
} state_t;

state_t current_state , next_state;


assign m_tick = (count == max_count - 1) ? 1'b1 : 1'b0;
//counter for m_tick
always @(posedge clk)
 begin
    if (rst || count == max_count - 1)
    count <= 6'b0;
    else if (count != max_count - 1)
    count <= count + 1;
end
 
always @(posedge clk)
begin 
    if (rst)
    current_state <= zero;
    else
    current_state <= next_state;
end

// next state and output logic
always @(*)
begin
    debounced_out = 1'b0;
    case(current_state)

        zero: begin
            if(sw==1'b0)
            next_state = zero;
            else
            next_state = wait1_1;
        end

        wait1_1: begin
            if(sw==1'b0)
            next_state = zero;
            else if (sw==1'b1 && m_tick==1'b0)
            next_state = wait1_1;
            else if (sw==1'b1 && m_tick==1'b1)
            next_state = wait1_2;
        end

        wait1_2: begin
            if(sw==1'b0)
            next_state = zero;
            else if (sw==1'b1 && m_tick==1'b0)
            next_state = wait1_2;
            else if (sw==1'b1 && m_tick==1'b1)
            next_state = wait1_3;
        end

        wait1_3: begin
            if(sw==1'b0)
            next_state = zero;
            else if (sw==1'b1 && m_tick==1'b0)
            next_state = wait1_3;
            else if (sw==1'b1 && m_tick==1'b1)
            next_state = one;
        end

        one : begin
            debounced_out = 1'b1;
            if(sw==1'b1)
            next_state = one;
            else if (sw==1'b0)
            next_state = wait0_1;
        end

        wait0_1 : begin
            debounced_out = 1'b1;
            if(sw==1'b1)
            next_state = one;
            else if (sw==1'b0 && m_tick==1'b0)
            next_state = wait0_1;
            else if (sw==1'b0 && m_tick==1'b1)
            next_state = wait0_2;
        end

        wait0_2 : begin
            debounced_out = 1'b1;
            if(sw==1'b1)
            next_state = one;
            else if (sw==1'b0 && m_tick==1'b0)
            next_state = wait0_2;
            else if (sw==1'b0 && m_tick==1'b1)
            next_state = wait0_3;
        end

        wait0_3 : begin
            debounced_out = 1'b1;
            if(sw==1'b1)
            next_state = one;
            else if (sw==1'b0 && m_tick==1'b0)
            next_state = wait0_3;
            else if (sw==1'b0 && m_tick==1'b1)
            next_state = zero;
        end

    endcase

end

endmodule