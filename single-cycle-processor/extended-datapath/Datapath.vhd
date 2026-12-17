library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.RF_Package.all;

entity Datapath is
    port (
        CLK : in STD_LOGIC;
        RST : in STD_LOGIC;
        RegWrite : in STD_LOGIC;
        RegDst : in STD_LOGIC_VECTOR(1 downto 0);
        ALUSrc : in STD_LOGIC;
        MemtoReg : in STD_LOGIC_VECTOR(1 downto 0);
        ALUOperation : in STD_LOGIC_VECTOR(3 downto 0);
        instr: in STD_LOGIC_VECTOR(31 downto 0);
        PCPlus4 : in STD_LOGIC_VECTOR(31 downto 0);
        ReadData : in STD_LOGIC_VECTOR(31 downto 0);
        RsValue: in std_logic_vector(31 downto 0);
        RtValue: in std_logic_vector(31 downto 0);
        WriteData : out STD_LOGIC_VECTOR(31 downto 0);
        ALUOut : out STD_LOGIC_VECTOR(31 downto 0);
        zero : out STD_LOGIC
    );
end entity;

architecture Behavioral of Datapath is

    signal rs_wire : STD_LOGIC_VECTOR(4 downto 0); -- register number - rs_wire
    signal rt_wire : STD_LOGIC_VECTOR(4 downto 0); -- register number - rt_wire
    signal rd_wire : STD_LOGIC_VECTOR(4 downto 0);-- register number - rd_wire
    signal imm_wire : STD_LOGIC_VECTOR(15 downto 0);
    signal write_sel_wire : STD_LOGIC_VECTOR(4 downto 0);
    signal sign_ext_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal data2_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_result_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_src_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal data1_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal write_data_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal enable_wire : STD_LOGIC;
    
begin

   rs_wire <= instr(25 downto 21);
   rt_wire <= instr(20 downto 16);
   rd_wire <= instr(15 downto 11);
   imm_wire <= instr(15 downto 0);
   write_sel_wire <= rd_wire when RegDst = "01" else rt_wire when regdst = "00" else "11111" when RegDst = "10" else "00000";
   sign_ext_wire <= (15 downto 0 => imm_wire(15)) & imm_wire;
   alu_src_wire <= sign_ext_wire when ALUSrc = '1' else data2_wire;
    enable_wire <= RegWrite and not RST;

    Rsvalue <= data1_wire;
    RtVlaue <= data2_wire;
    RegFile : entity work.register_file_BB
    port map (
        clk => CLK,
        read_sel1 => rs_wire,
        read_sel2 => rt_wire,
        write_sel => write_sel_wire,
        write_data => write_data_wire,
        write_ena => enable_wire,
        data1 => data1_wire, -- value inside register rs
        data2 => data2_wire -- value inside register rt
    );

ALUUnit : entity work.ALU
    port map (
        data1   => data1_wire,
        data2   => alu_src_wire,
        aluop   => ALUOperation,
        dataout => alu_result_wire,
        zflag   => zero
    );

    write_data_wire <= alu_result_wire when MemtoReg = "00" else ReadData when MemtoReg = "01" else PCPlus4 when MemtoReg = "10" else (others => '0');
    ALUOut <= alu_result_wire;
    WriteData <= data2_wire;

   

end Behavioral;

