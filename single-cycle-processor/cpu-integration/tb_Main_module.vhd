library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Tb_Main_module is
end entity;

architecture tb of Tb_Main_module is

    signal CLK : STD_LOGIC := '0';
    signal RST : STD_LOGIC := '1';
    signal Writedata : STD_LOGIC_VECTOR(31 downto 0);
    signal dataadr : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite : STD_LOGIC;
    signal write_count : integer := 0;

begin

    uut : entity work.Main_module
        port map (
            CLK => CLK,
            RST => RST,
            Writedata => Writedata,
            dataadr => dataadr,
            memwrite => memwrite
        );

    clk_process : process
    begin
        CLK <= '0';
        wait for 5 ns;
        CLK <= '1';
        wait for 5 ns;
    end process;

    rst_process : process
    begin
        wait for 20 ns;
        RST <= '0';
        wait;
    end process;

    monitor_process : process(CLK)
    begin
        if rising_edge(CLK) then
            if memwrite = '1' and RST = '0' then

                if write_count = 0 then

                    assert dataadr = x"00000050"
                        report "First write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000007"
                        report "First write: Incorrect data"
                        severity failure;

                elsif write_count = 1 then

                    assert dataadr = x"00000054"
                        report "Second write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000007"
                        report "Second write: Incorrect data"
                        severity failure;

                else

                    assert false
                        report "Unexpected memory write"
                        severity failure;

                end if;

                write_count <= write_count + 1;

                report "Write operation #" &
                    integer'image(write_count + 1) &
                    ": Address = " & to_hstring(dataadr) &
                    ", Data = " & to_hstring(Writedata);

            end if;
        end if;
    end process;

    finish_process : process
    begin
        wait for 200 ns;

        assert write_count = 2
            report "Incorrect number of memory writes"
            severity failure;

        report "All test cases passed successfully"
            severity note;

        std.env.stop;
        wait;
    end process;

end tb;