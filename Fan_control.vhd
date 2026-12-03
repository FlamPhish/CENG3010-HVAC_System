library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity Fan_control is
    Port (
	Sw_fan: in std_logic_vector(1 downto 0);
	Led_level: out std_logic_vector(1 downto 0)
    );
end Fan_control;
architecture Behavioral of Fan_control is
begin
process (Sw_fan)
begin
   case Sw_fan is
      when "00" => Led_level <= "01"; -- Low even when fan level is off
      when "01" => Led_level <= "01"; -- Low
      when "10" => Led_level <= "10"; -- Medium
      when "11" => Led_level <= "11"; -- High
      when others => Led_level <= "00"; -- Off
   end case;
end process;
end Behavioral;
