library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Datapath is
end tb_Datapath;

architecture Behavioral of tb_Datapath is

    signal CLK, RST, RegDst, ALUSrc, MemtoReg, RegWrite : std_logic := '0';
    signal Instr, ReadData : std_logic_vector(31 downto 0) := (others => '0');
    signal ALUOperation : std_logic_vector(3 downto 0) := "0010";
    signal ALUOut, WriteData : std_logic_vector(31 downto 0);
    signal Zero : std_logic;

begin

    DUT : entity work.Datapath
        port map (
            CLK => CLK, RST => RST,
            RegDst => RegDst, ALUSrc => ALUSrc,
            MemtoReg => MemtoReg, RegWrite => RegWrite,
            Instr => Instr, ReadData => ReadData,
            ALUOperation => ALUOperation,
            ALUOut => ALUOut, WriteData => WriteData, Zero => Zero
        );

    process
        procedure run_test (
            instruction : std_logic_vector(31 downto 0);
            operation : std_logic_vector(3 downto 0);
            expected : std_logic_vector(31 downto 0)
        ) is
        begin
            Instr <= instruction;
            ALUOperation <= operation;
            wait for 10 ns;
            assert ALUOut = expected report "ALU test failed" severity failure;
            if expected = x"00000000" then
                assert Zero = '1' report "Zero failed" severity failure;
            else
                assert Zero = '0' report "Zero failed" severity failure;
            end if;
            CLK <= '1'; wait for 10 ns;
            CLK <= '0'; wait for 10 ns;
        end procedure;

    begin
        RegWrite <= '1';
        ALUSrc <= '1';
        MemtoReg <= '1';

        ReadData <= x"00000064";
        run_test(x"8C100000", "0010", x"00000000");
        ReadData <= x"0000004B";
        run_test(x"8E08000C", "0010", x"00000070");
        ReadData <= x"00000019";
        run_test(x"8E09FFF8", "0010", x"0000005C");

        RegDst <= '1'; ALUSrc <= '0'; MemtoReg <= '0';
        run_test(x"01095020", "0010", x"00000064");
        run_test(x"01095822", "0110", x"00000032");
        run_test(x"01096024", "0000", x"00000009");
        run_test(x"01096825", "0001", x"0000005B");
        run_test(x"01097027", "1100", x"FFFFFFA4");
        run_test(x"0128782A", "0111", x"00000001");

        RegWrite <= '0'; ALUSrc <= '1'; RegDst <= '0';
        run_test(x"AE0AFFF8", "0010", x"0000005C");
        assert WriteData = x"00000064" report "SW failed" severity failure;

        ALUSrc <= '0';
        run_test(x"11500001", "0110", x"00000000");
        run_test(x"11690001", "0110", x"00000019");

        RegWrite <= '1'; RST <= '1'; ALUSrc <= '1'; MemtoReg <= '1';
        ReadData <= x"000003E7";
        run_test(x"8C080000", "0010", x"00000000");

        RST <= '0'; RegWrite <= '0';
        run_test(x"AE080000", "0010", x"00000064");
        assert WriteData = x"0000004B" report "Reset failed" severity failure;

        run_test(x"8C090000", "0010", x"00000000");
        run_test(x"AE090004", "0010", x"00000068");
        assert WriteData = x"00000019" report "RegWrite failed" severity failure;

        RegWrite <= '1';
        run_test(x"8C000000", "0010", x"00000000");
        RegWrite <= '0'; ALUSrc <= '0';
        run_test(x"00006020", "0010", x"00000000");

        report "All tests passed" severity note;
        wait;
    end process;
end Behavioral;
