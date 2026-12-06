library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_DataMemory is
end tb_DataMemory;

architecture behavior of tb_DataMemory is
  signal CLK, MemWrite, MemRead : STD_LOGIC := '0';
  signal Address   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal WriteData : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal ReadData  : STD_LOGIC_VECTOR(31 downto 0);

begin
  uut: entity work.DataMemory
    port map (
            CLK => CLK, 
            MemWrite => MemWrite, 
            MemRead => MemRead,
            Address => Address, 
            WriteData => WriteData, 
            ReadData => ReadData);

  clk_process: process
  begin
      CLK <= '0'; wait for 50 ns;
      CLK <= '1'; wait for 50 ns;
  end process;

  stim_proc: process
  begin
    
        -- 1. Write 7 to byte address 80 (0x00000050) with MemWrite = '1'
        Address   <= x"00000050";
        WriteData <= x"00000007";
        MemWrite  <= '1';
        wait for 100 ns; 
        assert ReadData = x"00000007" report "FAIL: Write/Read at address 80" severity error;

        -- 2. Attempt write 99 to address 80 with MemWrite = '0' 
        WriteData <= x"00000063";
        MemWrite  <= '0';
        wait for 100 ns;
        assert ReadData = x"00000007" report "FAIL: MemWrite=0 did not protect address 80" severity error;

        -- 3. Write 15 to byte address 84 
        Address   <= x"00000054";
        WriteData <= x"0000000F";
        MemWrite  <= '1';
        wait for 100 ns;
        assert ReadData = x"0000000F" report "FAIL: Write/Read at address 84" severity error;

        -- 4. Switch back to address 80 -> confirm both addresses hold independent values
        MemWrite <= '0';
        Address  <= x"00000050";
        wait for 20 ns;
        assert ReadData = x"00000007" report "FAIL: Address 80 overwritten by Address 84" severity error;

        report "DataMemory simulation passed" severity note;
        wait;
    end process;
end behavior;