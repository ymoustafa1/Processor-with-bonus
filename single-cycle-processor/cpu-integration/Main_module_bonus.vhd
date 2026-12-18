library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Main_module_bonus is
    port (
        CLK : in STD_LOGIC;
        RST : in STD_LOGIC;
        Writedata : out STD_LOGIC_VECTOR(31 downto 0);
        dataadr : out STD_LOGIC_VECTOR(31 downto 0);
        memwrite : out STD_LOGIC
    );
end entity;

architecture rtl of Main_module_bonus is
    signal instr : STD_LOGIC_VECTOR(31 downto 0);
    signal readdata : STD_LOGIC_VECTOR(31 downto 0);
    signal pc : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout : STD_LOGIC_VECTOR(31 downto 0);
    signal mem_read : STD_LOGIC;
    signal writedata_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite_wire : STD_LOGIC;
begin

    dataadr <= aluout;
    Writedata <= writedata_wire;
memwrite <= memwrite_wire;

    Mips : entity work.Mips
        port map (
            CLK => CLK,
            RST => RST,
            instr => instr,
            ReadData => readdata,
            WriteData => writedata_wire,
            ALUOut => aluout,
            pc => pc,
            mem_write => memwrite_wire,
            mem_read => mem_read
        );

    InstructionMemory : entity work.InstructionMemory_bonus
        port map (
            Address => pc,
            Instr => instr
        );

    DataMemory : entity work.DataMemory
        port map (
            CLK => CLK,
            Address => aluout,
            WriteData => writedata_wire,
            MemWrite => memwrite_wire,
            MemRead => mem_read,
            ReadData => readdata
        );
    

end rtl;

