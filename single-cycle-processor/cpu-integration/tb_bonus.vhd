library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Tb_bonus is
end entity;

architecture tb of Tb_bonus is

    signal CLK : STD_LOGIC := '0';
    signal RST : STD_LOGIC := '1';
    signal Writedata : STD_LOGIC_VECTOR(31 downto 0);
    signal dataadr : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite : STD_LOGIC;
    signal write_count : integer := 0;

begin

    uut : entity work.Main_module_bonus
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

                if write_count = 0 then --lwr setup

                    assert dataadr = x"00000014"
                        report "First write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000049"
                        report "First write: Incorrect data"
                        severity failure;

                elsif write_count = 1 then -- lwr

                    assert dataadr = x"00000050"
                        report "Second write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000049"
                        report "Second write: Incorrect data"
                        severity failure;

                elsif write_count = 2 then -- ble

                    assert dataadr = x"00000054"
                        report "Third write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Third write: Incorrect data"
                        severity failure;
                
                elsif write_count = 3 then -- bgt
                    
                    assert dataadr = x"00000058"
                        report "Fourth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Fourth write: Incorrect data"
                        severity failure;
                
                elsif write_count = 4 then -- bgt false

                    assert dataadr = x"0000005C"
                        report "Fifth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Fifth write: Incorrect data"
                        severity failure;

                elsif write_count = 5 then -- blt

                    assert dataadr = x"00000060"
                        report "Sixth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Sixth write: Incorrect data"
                        severity failure;

                elsif write_count = 6 then -- blt false
                    
                    assert dataadr = x"00000064"
                        report "Seventh write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Seventh write: Incorrect data"
                        severity failure;

                elsif write_count = 7 then -- bge
                    
                    assert dataadr = x"00000068"
                        report "Eighth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Eighth write: Incorrect data"
                        severity failure;

                elsif write_count = 8 then -- jm setup

                    assert dataadr = x"00000018"
                        report "Ninth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000098"
                        report "Ninth write: Incorrect data"
                        severity failure;

                elsif write_count = 9 then -- jm
                    
                    assert dataadr = x"0000006C"
                        report "Tenth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"00000001"
                        report "Tenth write: Incorrect data"
                        severity failure;

                elsif write_count = 10 then -- jalm setup

                    assert dataadr = x"0000001C"
                        report "Eleventh write: Incorrect address"
                        severity failure;

                    assert Writedata = x"000000AC"
                        report "Eleventh write: Incorrect data"
                        severity failure;

                elsif write_count = 11 then -- jalm return

                    assert dataadr = x"00000070"
                        report "Twelfth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"000000A8"
                        report "Twelfth write: Incorrect data"
                        severity failure;

                elsif write_count = 12 then -- jalr return
                    
                    assert dataadr = x"00000074"
                        report "Thirteenth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"000000B8"
                        report "Thirteenth write: Incorrect data"
                        severity failure;

                elsif write_count = 13 then -- $31 preserved
                    
                    assert dataadr = x"00000078"
                        report "Fourteenth write: Incorrect address"
                        severity failure;

                    assert Writedata = x"000000A8"
                        report "Fourteenth write: Incorrect data"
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
        wait for 600 ns;

        assert write_count = 14
            report "Incorrect number of memory writes"
            severity failure;

        report "All test cases passed successfully"
            severity note;

        std.env.stop;
        wait;
    end process;

end tb;