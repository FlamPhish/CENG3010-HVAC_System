library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity Thermal_control is
    Port (
	t_CLK : in  std_logic;		--Inputs
	t_Sw_src: in std_logic;
	t_Sw_fan: in std_logic_vector(1 downto 0);
	t_Btn_up: in std_logic;
	t_Btn_down: in std_logic;
	t_in_Temp: in std_logic_vector(7 downto 0);
	t_in_SP: in std_logic_vector(7 downto 0);
	t_Led_heat: out std_logic;	--Outputs
	t_Led_cool: out std_logic;
	t_Led_level: out std_logic_vector(1 downto 0);
	t_out_Temp: out std_logic_vector(7 downto 0);
	t_out_SP: out std_logic_vector(7 downto 0)
    );
end Thermal_control;
architecture Behavioral of Thermal_control is
	signal Temp: std_logic_vector(7 downto 0);
	signal SP: std_logic_vector(7 downto 0);
begin
   Temp<=t_in_Temp;
   SP<=t_in_SP;
   process (t_Btn_up, t_Btn_down, t_CLK)	--Changes Temp or SP. Possible debouce filter?
   begin
      if (t_CLK = '1' and t_CLK'event) then
         if (t_Sw_src='0') then	--Specified Temperature (SP) control
            if (t_Btn_up='1') then
	       if (unsigned(SP)<30) then	--Limit max SP to 30
	          SP<=unsigned(SP)+1;
	       end if;
	    elsif (t_Btn_down='1') then
	       if (unsigned(SP)>16) then	--Limit min SP to 16
	          SP<=unsigned(SP)-1;
	       end if;
	    end if;
         elsif (t_Sw_src='1') then	--Actual Temperature (Temp) control
            if (t_Btn_up='1') then
	       Temp<=unsigned(Temp)+1;
	    elsif (t_Btn_down='1') then
	       Temp<=unsigned(Temp)-1;
	    end if;
         end if;
      end if;
      t_out_Temp<=Temp;
      t_out_SP<=SP:
   end process;

   process(Temp, SP, t_CLK)		--Heats or cools the room
   begin
      if (t_CLK = '1' and t_CLK'event) then
         if (Temp>=unsigned(SP)-1 and Temp<=unsigned(SP)+1) then	--Idle
            t_Led_heat<='0';
            t_Led_cool<='0';
	    t_Led_level<="00";
         elsif (Temp<unsigned(SP)-1) then		--Heats room
            t_Led_heat<='1';
            Temp<=unsigned(Temp)+1 after 1s;
	    fan : entity work.Fan_control	--Fan control system
            	port map (
                   t_Sw_fan => Sw_fan,
            	   t_Led_level => Led_level
                );
         elsif (Temp>unsigned(SP)+1) then		--Cools room
            t_Led_cool<='1';
            Temp<=unsigned(Temp)-1 after 1s;
	    fan : entity work.Fan_control	--Fan control system
         	port map (
                   t_Sw_fan => Sw_fan,
            	   t_Led_level => Led_level
                );
         end if;
      end if;
      t_out_Temp<=Temp;
      t_out_SP<=SP:
   end process;
end Behavioral;
