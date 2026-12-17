library ieee;
use ieee.std_logic_1164.all;

entity ALUControl is
    port(
        ALUOp : in std_logic_vector(1 downto 0);
        Funct : in std_logic_vector(5 downto 0);
        ALUOperation : out std_logic_vector(3 downto 0);
        ALUValid : out std_logic
    );
end entity;

architecture behaviour of ALUControl is
begin
    proc: process(ALUOp, Funct)
    begin
            if 
                ALUOp = "00" then
                ALUOperation <= "0010"; -- add for lw/sw
                ALUValid <= '1';
            elsif 
                ALUOp = "01" then
                ALUOperation <= "0110"; -- sub for beq
                ALUValid <= '1';
            elsif 
                ALUOp = "10" then -- R-format
                if 
                    Funct = "100000" then
                    ALUOperation <= "0010"; -- add
                    ALUValid <= '1';
                elsif 
                    Funct = "100010" then
                    ALUOperation <= "0110"; -- sub
                    ALUValid <= '1';
                elsif 
                    Funct = "100100" then
                    ALUOperation <= "0000"; -- and
                    ALUValid <= '1';
                elsif 
                    Funct = "100101" then
                    ALUOperation <= "0001"; -- or
                    ALUValid <= '1';
                elsif 
                    Funct = "100111" then
                    ALUOperation <= "1100"; -- nor
                    ALUValid <='1';
                elsif 
                    Funct = "101010" then
                    ALUOperation <= "0111"; -- slt
                    ALUValid <= '1';
                -- bonus 
                elsif 
                    Funct = "110000" then
                    ALUOperation <= "0010"; -- lwr
                    ALUValid <= '1';
                elsif
                    Funct = "001001" then
                    ALUOperation <= "0010"; -- jalr
                    ALUValid <= '1';
                else 
                    ALUOperation <= "0010"; -- add is the defaault operation for invalid funct
                    ALUValid <= '0';
                end if;
            else 
                ALUOperation <= "0010"; -- default for invalid aluop
                ALUValid<='0';
            end if;
    end process proc;
end architecture;