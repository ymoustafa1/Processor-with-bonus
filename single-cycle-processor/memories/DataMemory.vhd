library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataMemory is
  port ( CLK : in  STD_LOGIC;
         MemWrite     : in STD_LOGIC;
         MemRead      : in STD_LOGIC;
         Address   : in  STD_LOGIC_VECTOR(31 downto 0);  
         WriteData : in  STD_LOGIC_VECTOR(31 downto 0);
         ReadData  : out STD_LOGIC_VECTOR(31 downto 0) );
end DataMemory;

architecture Behavioral of DataMemory is
type ram_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
  signal RAM : ram_type := (others => (others => '0'));  
  signal index : integer range 0 to 63;

begin
  index <= to_integer(unsigned(Address(7 downto 2)));   

  ReadData <= RAM(index) when MemRead = '1' else (others => '0');
  
  process (CLK)
  begin
    if rising_edge(CLK) then
      if MemWrite = '1' then
        RAM(index) <= WriteData;
      end if;
    end if;
  end process;
end Behavioral;