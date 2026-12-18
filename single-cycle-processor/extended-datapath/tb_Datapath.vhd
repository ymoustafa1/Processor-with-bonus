library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Datapath is
end tb_Datapath;

architecture Behavioral of tb_Datapath is

    signal CLK, RST : std_logic := '0';
    signal RegDst, ALUSrc, MemtoReg, RegWrite : std_logic := '0';
    signal Instr, ReadData : std_logic_vector(31 downto 0) := (others => '0');
    signal ALUOperation : std_logic_vector(3 downto 0) := "0010";
    signal ALUOut, WriteData : std_logic_vector(31 downto 0);
    signal Zero : std_logic;

begin

    DUT : entity work.Datapath
        port map (
            CLK => CLK,
            RST => RST,
            RegDst => RegDst,
            ALUSrc => ALUSrc,
            MemtoReg => MemtoReg,
            RegWrite => RegWrite,
            Instr => Instr,
            ReadData => ReadData,
            ALUOperation => ALUOperation,
            ALUOut => ALUOut,
            WriteData => WriteData,
            Zero => Zero
        );

    process

        procedure clock_cycle is
        begin
            CLK <= '1';
            wait for 10 ns;
            CLK <= '0';
            wait for 10 ns;
        end procedure;

    begin

        RegWrite <= '1';
        RegDst <= '0';
        ALUSrc <= '1';
        MemtoReg <= '1';
        ALUOperation <= "0010";

        Instr <= x"8C100000";
        ReadData <= x"00000064";
        wait for 10 ns;
        clock_cycle;

        Instr <= x"8E08000C";
        ReadData <= x"0000004B";
        wait for 10 ns;
        assert ALUOut = x"00000070"
            report "LW failed" severity failure;
        clock_cycle;

        Instr <= x"8E09FFF8";
        ReadData <= x"00000019";
        wait for 10 ns;
        assert ALUOut = x"0000005C"
            report "Negative offset failed" severity failure;
        clock_cycle;

        RegDst <= '1';
        ALUSrc <= '0';
        MemtoReg <= '0';

        Instr <= x"01095020";
        ALUOperation <= "0010";
        wait for 10 ns;
        assert ALUOut = x"00000064"
            report "ADD failed" severity failure;
        clock_cycle;

        Instr <= x"01095822";
        ALUOperation <= "0110";
        wait for 10 ns;
        assert ALUOut = x"00000032"
            report "SUB failed" severity failure;
        clock_cycle;

        Instr <= x"01096024";
        ALUOperation <= "0000";
        wait for 10 ns;
        assert ALUOut = x"00000009"
            report "AND failed" severity failure;
        clock_cycle;

        Instr <= x"01096825";
        ALUOperation <= "0001";
        wait for 10 ns;
        assert ALUOut = x"0000005B"
            report "OR failed" severity failure;
        clock_cycle;

        Instr <= x"01097027";
        ALUOperation <= "1100";
        wait for 10 ns;
        assert ALUOut = x"FFFFFFA4"
            report "NOR failed" severity failure;
        clock_cycle;

        Instr <= x"0128782A";
        ALUOperation <= "0111";
        wait for 10 ns;
        assert ALUOut = x"00000001"
            report "SLT failed" severity failure;
        clock_cycle;

        RegWrite <= '0';
        ALUSrc <= '1';
        ALUOperation <= "0010";
        Instr <= x"AE0AFFF8";
        wait for 10 ns;
        assert ALUOut = x"0000005C" and WriteData = x"00000064"
            report "SW failed" severity failure;
        clock_cycle;

        ALUSrc <= '0';
        ALUOperation <= "0110";
        Instr <= x"11500001";
        wait for 10 ns;
        assert Zero = '1'
            report "BEQ equal failed" severity failure;

        Instr <= x"11690001";
        wait for 10 ns;
        assert Zero = '0'
            report "BEQ unequal failed" severity failure;

        RegDst <= '0';
        ALUSrc <= '1';
        MemtoReg <= '1';
        ALUOperation <= "0010";
        RegWrite <= '1';
        RST <= '1';
        Instr <= x"8C080000";
        ReadData <= x"000003E7";
        wait for 10 ns;
        clock_cycle;

        RST <= '0';
        RegWrite <= '0';
        Instr <= x"AE080000";
        wait for 10 ns;
        assert WriteData = x"0000004B"
            report "Reset protection failed" severity failure;

        Instr <= x"8C090000";
        wait for 10 ns;
        clock_cycle;

        Instr <= x"AE090000";
        wait for 10 ns;
        assert WriteData = x"00000019"
            report "RegWrite protection failed" severity failure;

        RegWrite <= '1';
        Instr <= x"8C000000";
        wait for 10 ns;
        clock_cycle;

        RegWrite <= '0';
        Instr <= x"00000000";
        ALUSrc <= '0';
        wait for 10 ns;
        assert ALUOut = x"00000000" and Zero = '1'
            report "Zero register protection failed" severity failure;

        report "ALL TESTS PASSED" severity note;

        wait;

    end process;

end Behavioral;
