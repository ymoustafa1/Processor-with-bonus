library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity MainControl is
    port(
        Opcode : in STD_LOGIC_VECTOR(5 downto 0);
        RegDst : out STD_LOGIC_VECTOR(1 downto 0);
        Jump : out STD_LOGIC;
        Branch : out STD_LOGIC;
        MemRead : out STD_LOGIC;
        MemtoReg : out STD_LOGIC_VECTOR(1 downto 0);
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
    
    if (Opcode = "000000") or (Opcode = "100011") or (Opcode = "101011") or (Opcode = "000100") or(Opcode = "000010") or(Opcode = "001000")
    or (Opcode = "111000") or (Opcode = "111001") or (Opcode = "111010") or (Opcode = "111011") or (Opcode = "111100") or (Opcode = "111101") then
    RegDst(1) <= opcode(4);
    RegDst(0) <= not opcode(3) and not opcode(1);
    ALUSrc <= (Opcode(5) or Opcode(3)) and (not opcode (4) or opcode(2));
    MemtoReg(1) <= Opcode(2);
    MemtoReg(0) <= opcode(0);
    RegWrite <=(not Opcode(5) and not Opcode(2) and not Opcode(1))
         or (Opcode(5) and not Opcode(3))
         or (Opcode(3) and Opcode(2) and not Opcode(0));
    MemWrite <= Opcode(5) and not Opcode(4) and opcode(3);
    MemRead<=Opcode(5) and (opcode (2) or not Opcode(3));  
    Branch<= Opcode(2) or opcode(4);
    Jump<= (Opcode(2) and opcode(3)) or (opcode(1) and not Opcode(5));
    ALUOp(1) <= not Opcode(1) and not Opcode(2) and not Opcode(3);
    ALUOp(0) <= (Opcode(4) and not Opcode(2)) or
            (Opcode(2) and not Opcode(5));

    else
        RegDst   <= "00";
        ALUSrc   <= '0';
        MemtoReg <= "00";
        RegWrite <= '0';
        MemWrite <= '0';
        MemRead<='0';
        Jump<='0';
        Branch<='0';
        ALUOp<="00";
    end if;

end process;

end architecture;
