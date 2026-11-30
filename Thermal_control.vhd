library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity Thermal_control is
    Port (
	CLK : in  std_logic;		--Inputs
	Sw_src: in std_logic;
	Btn_up: in std_logic;
	Btn_down: in std_logic;
	Sw_fan: in std_logic_vector(1 downto 0);
	Led_level: out std_logic_vector(1 downto 0);
	in_Temp: in std_logic_vector(5 downto 0);
    );
end Thermal_control;
architecture Behavioral of Thermal_control is
	signal Temp: std_logic_vector(5 downto 0);
	signal SP: std_logic_vector(5 downto 0);
begin
   process (Btn_up, Btn_down)	--Changes Temp or SP. Possible debouce filter?
      if (Sw_src='0') then	--Specified Temperature (SP) control
         if (Btn_up='1') then
	    if (unsigned(SP)<30) then	--Limit max SP to 30
	       SP<=unsigned(SP)+1;
	    end if;
	 elsif (Btn_down='1') then
	    if (unsigned(SP)>16) then	--Limit min SP to 16
	       SP<=unsigned(SP)-1;
	    end if;
	 end if;
      elsif (Sw_src='1') then	--Actual Temperature (Temp) control
         if (Btn_up='1') then
	    Temp<=unsigned(Temp)+1;
	 elsif (Btn_down='1') then
	    Temp<=unsigned(Temp)-1;
	 end if;
      end if;
   end process;

   process(Temp, SP, CLK)		--Heats or cools the room
      if (CLK = '1' and CLK'event) then
         if (Temp>=unsigned(SP)-1 and Temp<=unsigned(SP)+1) then	--Idle
            Led_heat<='0';
            Led_cool<='0';
	    Led_level<="00";
         elsif (Temp<unsigned(SP)-1) then		--Heats room
            Led_heat<='1';
            Temp<=unsigned(Temp)+1 after 1s;
	    fan : entity work.Fan_control	--Fan control system
            	port map (
                   Sw_fan => Sw_fan,
            	   Led_level => Led_level
                );
         elsif (Temp>unsigned(SP)+1) then		--Cools room
            Led_cool<='1';
            Temp<=unsigned(Temp)-1 after 1s;
	    fan : entity work.Fan_control	--Fan control system
         	port map (
                   Sw_fan => Sw_fan,
            	   Led_level => Led_level
                );
         end if;
   end process;
end Behavioral;
