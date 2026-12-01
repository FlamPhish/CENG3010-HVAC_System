-- Port Mapping
-- CLK		100 MHz clock
-- Reset	Button Middle
-- Sw_on	SW15
-- Sw_fan	SW1, SW0
-- Sw_src	SW14
-- Sw_freeze	SW13
-- Btn_up	Button Up
-- Btn_down	Button Down
-- Led_heat 	Led15
-- Led_cool	Led14
-- Led_on	Led12
-- Led_level	Led1, Led2, Led3
-- Display	7-segment displays

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity System_mode is
    Port (
	CLK : in  std_logic;		--Inputs
	Reset: in std_logic;
	Sw_on: in std_logic;
	Sw_fan: in std_logic_vector(1 downto 0);
	Sw_src: in std_logic;
	Sw_freeze: in std_logic;
	Btn_up: in std_logic;
	Btn_down: in std_logic;
	Led_on: out std_logic;		--Outputs
	Led_heat: out std_logic;
	Led_cool: out std_logic;
	Led_level: out std_logic_vector(1 downto 0);
	Display_1: out std_logic_vector(6 downto 0);
	Display_2: out std_logic_vector(6 downto 0);
	Display_3: out std_logic_vector(6 downto 0);
	Display_4: out std_logic_vector(6 downto 0)
    );
end System_mode;
architecture Behavioral of System_mode is
	signal Temp: std_logic_vector(7 downto 0):="00010000";	--Initial temp at 16
	signal out_Temp: std_logic_vector(7 downto 0);
	signal bcd_Temp: std_logic_vector(11 downto 0);
	signal SP: std_logic_vector(7 downto 0):="00010000";	--Initial SP at 16
	signal out_SP: std_logic_vector(7 downto 0);
	signal bcd_SP: std_logic_vector(11 downto 0);
begin
   process (CLK, Reset)
   begin
      if (Reset='0') then		--Only allows system process when reset = 0 and Sw_on = 1
         if (Sw_on='1') then
	    Led_on<='1';
            if (CLK = '1' and CLK'event and Sw_freeze='0') then	--Processes trigger on rising edge. Stop clk when freeze = 1
 	       thermal : entity work.Thermal_control	--Thermal control system
                  port map (				--Processess any change to Temp or SP,
                     t_CLK       => CLK,		--decides to heat or cool,
		     t_Sw_src    => Sw_src,		--and outputs and updates Temp and SP
		     t_Sw_fan    => Sw_fan,
		     t_Btn_up    => Btn_up,
		     t_Btn_down  => Btn_down,
		     t_in_Temp   => Temp,
		     t_in_SP     => SP,
		     t_Led_heat  => Led_heat,
		     t_Led_cool  => Led_cool,
		     t_Led_level => Led_level,
		     t_out_Temp  => out_Temp,
		     t_out_SP    => out_SP
                  );
	       Temp<=out_Temp;
	       SP<=out_SP;

	       bcd1 : entity work.bin8_to_bcd		--Temp BCD
        	  port map (
		     BIN => Temp,
		     BCD => bcd_Temp
                  );
	       disp1 : entity work.bcd_to_7seg		--10's Temp display
        	  port map (
		     bcd => bcd_Temp(7 downto 4),
		     blank => '0',
		     seg => Display_1
                  );
	       disp2 : entity work.bcd_to_7seg		--1's Temp display
        	  port map (
		     bcd => bcd_Temp(3 downto 0),
		     blank => '0',
		     seg => Display_2
                  );
	       bcd2 : entity work.bin8_to_bcd		--SP BCD
        	  port map (
		     BIN => SP,
		     BCD => bcd_SP
                  );
	       disp3 : entity work.bcd_to_7seg		--10's SP display
        	  port map (
		     bcd => bcd_SP(7 downto 4),
		     blank => '0',
		     seg => Display_3
                  );
	       disp4 : entity work.bcd_to_7seg		--1's SP display
        	  port map (
		     bcd => bcd_Temp(3 downto 0),
		     blank => '0',
		     seg => Display_4
                  );
            end if;
         elsif (Sw_on='0') then
	    Led_on<='0';
         end if;
      elsif (Reset='1') then		--Resets all outputs to 0
         Temp<="00010000";		--Resets temp to 16
	 SP<="00010000";		--Resets SP to 16
	 Led_on<='0';
	 Led_heat<='0';
	 Led_cool<='0';
	 Led_level<="00";
	 Display_1<="1000000";
	 Display_2<="1000000";
	 Display_3<="1000000";
	 Display_4<="1000000";
      end if;
   end process;
end Behavioral;
