library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Mips is
    port (
        CLK : in STD_LOGIC;
        RST : in STD_LOGIC;
        instr: in STD_LOGIC_VECTOR(31 downto 0);
        ReadData : in STD_LOGIC_VECTOR(31 downto 0);
        WriteData : out STD_LOGIC_VECTOR(31 downto 0);
        ALUOut : out STD_LOGIC_VECTOR(31 downto 0);
        pc : out STD_LOGIC_VECTOR(31 downto 0);
        mem_write : out STD_LOGIC;
        mem_read : out STD_LOGIC
    );
end entity;

architecture Behavioral of Mips is

    signal opcode : STD_LOGIC_VECTOR(5 downto 0);
    signal funct : STD_LOGIC_VECTOR(5 downto 0);
    signal regdst : STD_LOGIC;
    signal jump : STD_LOGIC;
    signal branch : STD_LOGIC;
    signal memtoreg : STD_LOGIC;
    signal aluop : STD_LOGIC_VECTOR(1 downto 0);
    signal alusrc : STD_LOGIC;
    signal regwrite_raw : STD_LOGIC;
    signal aluoperation : STD_LOGIC_VECTOR(3 downto 0);
    signal aluvalid : STD_LOGIC;
    signal zero : STD_LOGIC;
    signal mem_write_raw : STD_LOGIC;
    signal regwrite : STD_LOGIC;

    


begin
    mem_write <= mem_write_raw and not RST;
    regwrite <= regwrite_raw and aluvalid;

    opcode <= instr(31 downto 26);
    funct <= instr(5 downto 0);

    cu : entity work.MainControl
        port map (
            Opcode => opcode,
            RegDst => regdst,
            Jump => jump,
            Branch => branch,
            MemRead => mem_read,
            MemtoReg => memtoreg,
            ALUOp => aluop,
            MemWrite => mem_write_raw,
            ALUSrc => alusrc,
            RegWrite => regwrite_raw
        );

    alucu : entity work.ALUControl
        port map (
            ALUOp => aluop,
            Funct => funct,
            ALUOperation => aluoperation,
            ALUValid => aluvalid
        );

    dp : entity work.DataPath
        port map (
            CLK => CLK,
            RST => RST,
            RegWrite => regwrite,
            Regdst => regdst,
            ALUSrc => alusrc,
            MemtoReg => memtoreg,
            ALUOperation => aluoperation,
            Instr => instr,
            ReadData => ReadData,
            WriteData => WriteData,
            ALUOut => ALUOut,
            Zero => zero
        );

    npc : entity work.NextPC
        port map (
            CLK => CLK,
            RST => RST,
            Jump => jump,
            Branch => branch,
            Zero => zero,
            Instr => instr,
            PC => pc
        );

        end behavioral;

    

