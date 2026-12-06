library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionMemory is
    port (
        Address : in  STD_LOGIC_VECTOR(31 downto 0);
        Instr   : out STD_LOGIC_VECTOR(31 downto 0)
    );
end InstructionMemory;

architecture behavioral of InstructionMemory is
type rom_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    constant ROM : rom_type := (
        0  => x"20020005", -- 0x00: addi $2, $0, 5
        1  => x"2003000c", -- 0x04: addi $3, $0, 12
        2  => x"2067fff7", -- 0x08: addi $7, $3, -9
        3  => x"00e22025", -- 0x0C: or   $4, $7, $2
        4  => x"00642824", -- 0x10: and  $5, $3, $4
        5  => x"00a42820", -- 0x14: add  $5, $5, $4
        6  => x"10a7000a", -- 0x18: beq  $5, $7, end        (not taken)
        7  => x"0064202a", -- 0x1C: slt  $4, $3, $4
        8  => x"10800001", -- 0x20: beq  $4, $0, around     (taken)
        9  => x"20050000", -- 0x24: addi $5, $0, 0          (skipped)
        10 => x"00e2202a", -- 0x28: around: slt $4, $7, $2
        11 => x"00853820", -- 0x2C: add  $7, $4, $5
        12 => x"00e23822", -- 0x30: sub  $7, $7, $2
        13 => x"ac670044", -- 0x34: sw   $7, 68($3)         mem[80]=7
        14 => x"8c020050", -- 0x38: lw   $2, 80($0)         $2 = 7
        15 => x"08000011", -- 0x3C: j    end                (taken)
        16 => x"20020001", -- 0x40: addi $2, $0, 1          (skipped)
        17 => x"ac020054", -- 0x44: end: sw $2, 84($0)      mem[84]=7
        others => x"00000000"
    );

begin
    Instr <= ROM(to_integer(unsigned(Address(7 downto 2))));
end behavioral;