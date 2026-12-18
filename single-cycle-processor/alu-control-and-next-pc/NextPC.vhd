library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.npc_package.all;

entity NextPC is
    port(
        CLK: in std_logic;
        RST: in std_logic;
        Branch: in std_logic;
        Jump: in std_logic;
        Zero: in std_logic;
        RsValue: in std_logic_vector(31 downto 0);
        RtValue: in std_logic_vector(31 downto 0);
        Instr: in std_logic_vector(31 downto 0);
        read_data: in std_logic_vector(31 downto 0);
        pcplus4_out: out std_logic_vector(31 downto 0);
        PC: out std_logic_vector(31 downto 0)
    );
end entity;

architecture behaviour of NextPC is
    signal currentPC: std_logic_vector(31 downto 0);
    signal pcPlus4: std_logic_vector(31 downto 0);
    signal beqAddress: std_logic_vector(31 downto 0);
    signal jAddress: std_logic_vector(31 downto 0);
    signal nxtPC: std_logic_vector(31 downto 0);
    signal mux1_sel: std_logic;
    signal mux1_out: std_logic_vector(31 downto 0);
    signal Opcode: std_logic_vector(5 downto 0);
    signal funct: std_logic_vector(5 downto 0);
begin
    Opcode <= Instr(31 downto 26);
    funct <= Instr(5 downto 0);
    branch_sel: process(RsValue, RtValue, zero, Opcode, Branch)
    begin
        mux1_sel <= '0';
        if Branch = '1' then
        if Opcode = "000100" and zero = '1' then -- beq
            mux1_sel <= '1';
        elsif opcode = "111000" and signed(rsvalue) <= signed(rtvalue) then -- ble
            mux1_sel <= '1';
        elsif opcode = "111001" and signed(rsvalue) > signed(rtvalue) then -- bgt
            mux1_sel <= '1';
        elsif opcode = "111010" and signed(rsvalue) < signed(rtvalue) then -- blt
            mux1_sel <= '1';
        elsif opcode = "111011" and signed(rsvalue) >= signed(rtvalue) then -- bge
            mux1_sel <= '1';
        else
            mux1_sel <= '0';
        end if;
        end if;
    end process;
    
    PCReg: D_PCReg_32
    generic map (n => 32)
        port map(
            clk => CLK,
            rst => RST,
            d => nxtPC,
            q => currentPC
        );

    PC <= currentPC;
    pcplus4_out <= pcPlus4;
    pcPlus4 <= std_logic_vector(unsigned(currentPC) + 4);

    beqAddress <= std_logic_vector(unsigned(pcPlus4) +
    unsigned(shift_left(
        resize(signed(Instr(15 downto 0)), 32), 2)
        )
        );
            jump_address: process(Opcode, pcPlus4, funct, RsValue, Instr, read_data)
            begin
                if Opcode = "000010" then --j
                    jAddress <= pcPlus4(31 downto 28) & (Instr(25 downto 0) & "00");
                elsif Opcode = "000011" then --jal
                    jAddress <= pcPlus4(31 downto 28) & (Instr(25 downto 0) & "00");
                elsif Opcode = "111101" then --jm
                    jAddress <= read_data;
                elsif Opcode = "111100" then --jalm
                    jAddress <= read_data;
                elsif Opcode = "000000" and funct = "001001" then --jalr
                    jAddress <= RsValue;
                else
                    jAddress <= (others => '0');
                end if;
                end process;
    mux_1: MUX2
    generic map (n => 32)
        port map (
            read_sel => mux1_sel,
            I0 => pcPlus4,
            I1 => beqAddress,
            data => mux1_out
        );
    
    mux_2: MUX2
    generic map (n => 32)
        port map(
            read_sel => Jump,
            I0 => mux1_out,
            I1 => jAddress,
            data => nxtPC
        );

end architecture;