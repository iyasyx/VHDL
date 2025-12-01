library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SimpleCPU is
    Port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;
        pc_out : out unsigned(5 downto 0);
        reg0_out : out unsigned(5 downto 0);  -- R0
        reg1_out : out unsigned(5 downto 0);  -- R1
        reg2_out : out unsigned(5 downto 0);  -- R2
        reg3_out : out unsigned(5 downto 0)   -- R3
    );
end SimpleCPU;

architecture Behavioral of SimpleCPU is
    type mem_type is array (0 to 63) of unsigned(5 downto 0);
       -- (7 + 4)= 11              --1--
--  signal mem : mem_type := (
--    0 => "000000",
--    1 => "000111",
--    2 => "000100",
--    3 => "000100",
--    4 => "010001",
--    5 => "111111",
--    others => (others => '0')
--);   	   

	 -- (6*8)=(8+8+8+8+8+8)= 48    --2--
--signal mem : mem_type := (
--    0 => "000000",  -- LOAD R0, 8
--    1 => "001000",  -- 8
--    2 => "000100",  -- LOAD R1, 6
--    3 => "000110",  -- 6
--    4 => "001000",  -- LOAD R2, 0
--    5 => "000000",  -- 0
--    6 => "001100",  -- LOAD R3, 1
--    7 => "000001",  -- 1
--    8 => "110100",  -- JNZ R1, LOOP_BODY
--    9 => "001010",  -- LOOP_BODY = 10
--   10 => "110100",  -- JNZ R1, END
--   11 => "001100",  -- END = 12
--   12 => "011000",  -- ADD R2, R0
--   13 => "100111",  -- SUB R1, R3
--   14 => "110100",  -- JNZ R1, LOOP
--   15 => "001000",  -- LOOP = 8
--   16 => "111111",  -- HLT
--   others => (others => '0')
--);		

	 -- (6 * 8) = 48               --3--
 signal mem : mem_type := (
        0 => "000000",  -- LOAD R0, 8
        1 => "001000",  -- 8
        2 => "000100",  -- LOAD R1, 6
        3 => "000110",  -- 6
        4 => "110001",  -- MUL R0, R1 (opcode 11, Rx=00, Ry=01)
        5 => "111111",  -- HLT
        others => (others => '0')
    );
    
    signal pc : unsigned(5 downto 0) := (others => '0');
    signal ir : unsigned(5 downto 0) := (others => '0');
    type reg_array is array (0 to 3) of unsigned(5 downto 0); 
    signal regs : reg_array := (others => (others => '0'));
    
    type state_type is (S0, S1, S2, S3, S4, S5, S6, S7, SHALT);  -- S7
    signal state : state_type := S0;  
  
begin
    process(clk, rst)
    begin
        if rst = '1' then
            state <= S0;
            pc <= (others => '0');
        elsif rising_edge(clk) then
            case state is
                when S0 =>  -- Reset
                    pc <= (others => '0');
                    state <= S1;
                when S1 =>  -- Fetch
                    ir <= mem(to_integer(pc));
                    pc <= pc + 1;
                    state <= S2;
                when S2 =>  -- Decode
                    if ir = "111111" then  -- HLT 
                        state <= SHALT;
                    else
                        case ir(5 downto 4) is
                            when "00" => state <= S3;  -- LOAD (operand ?? mem ????)
                            when "01" => state <= S4;  -- ADD (Rx + Ry)
                            when "10" => state <= S5;  -- SUB (Rx - Ry)
                            when "11" => 
                                if ir(1 downto 0) = "00" then
                                    state <= S6;  -- JNZ (operand ?? mem ????)
                                elsif ir(1 downto 0) = "01" then  --3--
                                    state <= S7;  
                                else
                                    state <= S1;  
								end if;
                            when others => state <= S1;
                        end case;
                    end if;
                when S3 =>  -- LOAD: Rx <= M[PC], PC +=1
                    regs(to_integer(ir(3 downto 2))) <= mem(to_integer(pc));
                    pc <= pc + 1;
                    state <= S1;
                when S4 =>  -- ADD: Rx <= Rx + Ry
                    regs(to_integer(ir(3 downto 2))) <= regs(to_integer(ir(3 downto 2))) + regs(to_integer(ir(1 downto 0)));
                    state <= S1;
                when S5 =>  -- SUB: Rx <= Rx - Ry
                    regs(to_integer(ir(3 downto 2))) <= regs(to_integer(ir(3 downto 2))) - regs(to_integer(ir(1 downto 0)));
                    state <= S1;
                when S6 =>  -- JNZ: if Rx /= 0 then PC <= M[PC] else PC +=1
                    if regs(to_integer(ir(3 downto 2))) /= 0 then
                        pc <= mem(to_integer(pc));
                    else
                        pc <= pc + 1;
                    end if;
                    state <= S1;
				when S7 =>  -- MUL: Rx <= (Rx * Ry) [5:0] 			--3--
                    regs(to_integer(ir(3 downto 2))) <= resize(regs(to_integer(ir(3 downto 2))) * regs(to_integer(ir(1 downto 0))), 6);
                    state <= S1;
                when SHALT =>  -- Halt
                    state <= SHALT;  
                when others => state <= S1;
            end case;
        end if;
    end process;
	pc_out <= pc;
    reg0_out <= regs(0);  -- R0
    reg1_out <= regs(1);  -- R1
    reg2_out <= regs(2);  -- R2
    reg3_out <= regs(3);  -- R3

end Behavioral;