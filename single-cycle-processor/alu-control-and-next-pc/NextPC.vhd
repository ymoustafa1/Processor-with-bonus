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
        Instr: in std_logic_vector(31 downto 0);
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
begin

    mux1_sel <= Branch and Zero;
    PCReg: D_PCReg_32
    generic map (n => 32)
        port map(
            clk => CLK,
            rst => RST,
            d => nxtPC,
            q => currentPC
        );

    PC <= currentPC;
    pcPlus4 <= std_logic_vector(unsigned(currentPC) + 4);

    beqAddress <= std_logic_vector(unsigned(pcPlus4) +
    unsigned(shift_left(
        resize(signed(Instr(15 downto 0)), 32), 2)
        )
        );

    jAddress <= pcPlus4(31 downto 28) & (Instr(25 downto 0) & "00");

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