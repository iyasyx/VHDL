library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_SimpleCPU is
end tb_SimpleCPU;

architecture Behavioral of tb_SimpleCPU is
    component SimpleCPU
        Port (
            clk : in STD_LOGIC;
            rst : in STD_LOGIC;
            pc_out : out unsigned(5 downto 0);
            reg0_out : out unsigned(5 downto 0);
            reg1_out : out unsigned(5 downto 0);
            reg2_out : out unsigned(5 downto 0);
            reg3_out : out unsigned(5 downto 0)
        );
    end component;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '1';
    signal pc_out : unsigned(5 downto 0);
    signal reg0_out : unsigned(5 downto 0);
    signal reg1_out : unsigned(5 downto 0);
    signal reg2_out : unsigned(5 downto 0);
    signal reg3_out : unsigned(5 downto 0);

    constant CLK_PERIOD : time := 20 ns;

begin

    uut: SimpleCPU port map (
        clk => clk,
        rst => rst,
        pc_out => pc_out,
        reg0_out => reg0_out,
        reg1_out => reg1_out,
        reg2_out => reg2_out,
        reg3_out => reg3_out
    );

    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    stim_proc: process
    begin
        wait for CLK_PERIOD * 2;
        rst <= '0';

        -- ??? ?? CPU ??????? ?? ???? ???
    --    wait for CLK_PERIOD * 10;		  --1
       -- if reg0_out = "001011" then  -- 7 + 4 = 11
          --  assert true report "Test Passed: R0 = 11" severity note;
      --  else
      --      assert false report "Test Failed: R0 = " & integer'image(to_integer(reg0_out)) severity error;
      --  end if;	 
	  
	 -- wait for CLK_PERIOD * 50;		--2
	     -- Check the result: R2 = 48 (6*8)
     --   if reg2_out = "110000" then  -- 48 
     --       assert true report "Test Passed: R2 = 48" severity note;
     --   else
     --       assert false report "Test Failed: R2 = " & integer'image(to_integer(reg2_out)) severity error;
     --   end if;	
		
		
		
        wait for CLK_PERIOD * 20;
        if reg0_out = "110000" then  -- 8 * 6 = 48
            assert true report "Test Passed: R0 = 48" severity note;
        else
            assert false report "Test Failed: R0 = " & integer'image(to_integer(reg0_out)) severity error;
        end if;

        wait;
    end process;

end Behavioral;