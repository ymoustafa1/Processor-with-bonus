library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity MainControl is
    port(
        Opcode : in STD_LOGIC_VECTOR(5 downto 0);
        RegDst : out STD_LOGIC;
        Jump : out STD_LOGIC;
        Branch : out STD_LOGIC;
        MemRead : out STD_LOGIC;
        MemtoReg : out STD_LOGIC;
        ALUOp : out STD_LOGIC_VECTOR(1 downto 0);
        MemWrite : out STD_LOGIC;
        ALUSrc : out STD_LOGIC;
        RegWrite: out STD_LOGIC

    ); 
end entity;

architecture behaviour of MainControl is

begin
 
    process(Opcode)
    begin
    
    if (Opcode = "000000") or (Opcode = "100011") or (Opcode = "101011") or (Opcode = "000100") or(Opcode = "000010") or(Opcode = "001000") then
    RegDst <= not Opcode(5) and not Opcode(3);
    ALUSrc <= Opcode(5) or Opcode(3);
    MemtoReg <= Opcode(5);
    RegWrite <= ((not Opcode(5)) and (not Opcode(4)) and (not Opcode(3)) and (not Opcode(2)) and (not Opcode(1)) and (not Opcode(0)))
            or
            (Opcode(5) and (not Opcode(4)) and (not Opcode(3)) and (not Opcode(2)) and Opcode(1) and Opcode(0))
            or
            ((not Opcode(5)) and (not Opcode(4)) and Opcode(3) and (not Opcode(2)) and (not Opcode(1)) and (not Opcode(0)));
    MemWrite <= Opcode(3) and Opcode(5);
    MemRead<=Opcode(5) and (not Opcode(3));  
    Branch<= Opcode(2);
    Jump<= Opcode(1) and (not Opcode(0));
    ALUOp<= "10" when Opcode = "000000" else
        "01" when Opcode="000100" else
        "00";

    else
        RegDst   <= '0';
        ALUSrc   <= '0';
        MemtoReg <= '0';
        RegWrite <= '0';
        MemWrite <= '0';
        MemRead<='0';
        Jump<='0';
        Branch<='0';
        ALUOp<="00";
    end if;

end process;

end architecture;
