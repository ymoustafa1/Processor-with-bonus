library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_InstructionMemory is
end tb_InstructionMemory;

architecture behavior of tb_InstructionMemory is
    signal Address : std_logic_vector(31 downto 0) := (others => '0');
    signal Instr   : std_logic_vector(31 downto 0);
begin
    uut : entity work.InstructionMemory
        port map (
            Address => Address,
            Instr   => Instr
        );

    stim_proc : process
    begin
        -- Address 0 -> (addi $2, $0, 5)
        Address <= x"00000000";
        wait for 50 ns;
        assert Instr = x"20020005" report "FAIL at Address 0" severity error;

        -- Hold Address 0 
        wait for 50 ns;
        assert Instr = x"20020005" report "FAIL holding Address 0" severity error;

        -- Address 4 -> (addi $3, $0, 12)
        Address <= x"00000004";
        wait for 100 ns;
        assert Instr = x"2003000c" report "FAIL at Address 4" severity error;

        -- Address 8 -> (addi $7, $3, -9)
        Address <= x"00000008";
        wait for 100 ns;
        assert Instr = x"2067fff7" report "FAIL at Address 8" severity error;

        report "InstructionMemory simulation passed" severity note;
        wait;
    end process;
end behavior;